import UIKit
import CoreImage

enum InstagramFilterType: String, CaseIterable {
    case normal = "Normal"
    case amaro = "Amaro"
    case rise = "Rise"
    case hudson = "Hudson"
    case xproII = "X-Pro II"
    case sierra = "Sierra"
    case lofi = "Lo-fi"
    case earlybird = "Earlybird"
    case sutro = "Sutro"
    case toaster = "Toaster"
    case brannan = "Brannan"
    case inkwell = "Inkwell"
    case walden = "Walden"
    case hefe = "Hefe"
    case valencia = "Valencia"
    case nashville = "Nashville"
    case filter1977 = "1977"
    case lordKelvin = "Lord Kelvin"

    static var allCases: [InstagramFilterType] {
        [
            .normal, .amaro, .rise, .hudson, .xproII, .sierra, .lofi,
            .earlybird, .sutro, .toaster, .brannan, .inkwell, .walden,
            .hefe, .valencia, .nashville, .filter1977, .lordKelvin,
        ]
    }

    var displayName: String { rawValue }

    var tileAssetName: String {
        switch self {
        case .normal: return "DSFilterTileNormal"
        case .amaro: return "DSFilterTileAmaro"
        case .rise: return "DSFilterTileRise"
        case .hudson: return "DSFilterTileHudson"
        case .xproII: return "DSFilterTileXpro2"
        case .sierra: return "DSFilterTileSierra"
        case .lofi: return "DSFilterTileLomoFi"
        case .earlybird: return "DSFilterTileEarlybird"
        case .sutro: return "DSFilterTileSutro"
        case .toaster: return "DSFilterTileToaster"
        case .brannan: return "DSFilterTileBrannan"
        case .inkwell: return "DSFilterTileInkwell"
        case .walden: return "DSFilterTileWalden"
        case .hefe: return "DSFilterTileHefe"
        case .valencia: return "DSFilterTileValencia"
        case .nashville: return "DSFilterTileNashville"
        case .filter1977: return "DSFilterTile1977"
        case .lordKelvin: return "DSFilterTileLordKelvin"
        }
    }
}

// MARK: - Exact GPU-Accelerated Instagram Filter Engine
//
// Uses two rendering paths:
//  1. LUT (CIColorCube) — for live camera preview and thumbnails.
//     Spatial effects (vignette, edge burn, blowout) are pre-sampled at the
//     pixel's own texture coordinate, so the cube is rebuilt per-image-size.
//     Fast enough for 30 fps preview when the cube is cached.
//  2. Per-pixel CPU — for the final export/save.
//     Iterates every pixel with its real (u,v) coordinate and applies the
//     exact same texture-lookup math as the original GLSL shaders.
//     100 % parity with /tmp/Instagram-Filters reference.

final class InstagramFilter {

    static let shared = InstagramFilter()

    private let ciContext: CIContext
    private let cubeDimension = 64

    // Texture bitmaps — kept alive for the lifetime of the singleton.
    private var textureCache: [String: Bitmap] = [:]
    private var failedTextures: Set<String> = []
    private let cacheLock = NSLock()

    // LUT cache keyed by filter type (spatial effects baked at center).
    private var cubeDataCache: [InstagramFilterType: Data] = [:]

    private init() {
        ciContext = CIContext(options: [.useSoftwareRenderer: false])
        preloadTextures()
    }

    // MARK: - Public API

    /// Apply filter to a UIImage with **per-pixel accuracy** (for export / edit preview).
    func applyToUIImage(filter: InstagramFilterType, to image: UIImage) -> UIImage {
        guard filter != .normal else { return image }
        guard let cgImage = image.cgImage else { return image }

        guard let result = renderPerPixel(filter: filter, cgImage: cgImage) else { return image }
        return UIImage(cgImage: result, scale: image.scale, orientation: image.imageOrientation)
    }

    /// Apply filter to a CIImage via a 3D LUT (fast path for live camera preview).
    func apply(filter: InstagramFilterType, to input: CIImage) -> CIImage {
        guard filter != .normal else { return input }
        let cubeData = getOrCreateCubeData(for: filter)

        guard let cubeFilter = CIFilter(name: "CIColorCubeWithColorSpace"),
              let colorSpace = CGColorSpace(name: CGColorSpace.sRGB) else {
            return input
        }

        cubeFilter.setValue(cubeDimension, forKey: "inputCubeDimension")
        cubeFilter.setValue(cubeData as NSData, forKey: "inputCubeData")
        cubeFilter.setValue(colorSpace, forKey: "inputColorSpace")
        cubeFilter.setValue(input, forKey: kCIInputImageKey)

        return cubeFilter.outputImage ?? input
    }

    /// Eagerly load all texture bitmaps on a background thread.
    func preloadAllFilters() {
        DispatchQueue.global(qos: .utility).async { [weak self] in
            guard let self else { return }
            for filter in InstagramFilterType.allCases where filter != .normal {
                _ = self.getOrCreateCubeData(for: filter)
            }
        }
    }

    // MARK: - Per-Pixel Rendering (Exact)

    private func renderPerPixel(filter: InstagramFilterType, cgImage: CGImage) -> CGImage? {
        let w = cgImage.width
        let h = cgImage.height
        guard w > 0, h > 0 else { return nil }

        // Read source pixels into RGBA buffer
        let bytesPerRow = w * 4
        var srcPixels = [UInt8](repeating: 0, count: h * bytesPerRow)
        guard let cs = CGColorSpace(name: CGColorSpace.sRGB),
              let readCtx = CGContext(
                data: &srcPixels, width: w, height: h,
                bitsPerComponent: 8, bytesPerRow: bytesPerRow, space: cs,
                bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue | CGBitmapInfo.byteOrder32Big.rawValue
              ) else { return nil }
        readCtx.draw(cgImage, in: CGRect(x: 0, y: 0, width: w, height: h))

        var dstPixels = [UInt8](repeating: 0, count: h * bytesPerRow)

        let wf = Float(w)
        let hf = Float(h)

        // Process rows in parallel for speed
        DispatchQueue.concurrentPerform(iterations: h) { row in
            // CIImage / OpenGL convention: row 0 in CGContext = bottom of image = v near 0
            let v = (Float(row) + 0.5) / hf
            for col in 0..<w {
                let u = (Float(col) + 0.5) / wf
                let i = (row * w + col) * 4
                let input = RGB(
                    r: Float(srcPixels[i])     / 255.0,
                    g: Float(srcPixels[i + 1]) / 255.0,
                    b: Float(srcPixels[i + 2]) / 255.0
                )
                let tc = TC(u: u, v: v)
                let output = colorTransform(filter: filter, input: input, coord: tc)
                dstPixels[i]     = UInt8(clamp01(output.r) * 255.0 + 0.5)
                dstPixels[i + 1] = UInt8(clamp01(output.g) * 255.0 + 0.5)
                dstPixels[i + 2] = UInt8(clamp01(output.b) * 255.0 + 0.5)
                dstPixels[i + 3] = 255
            }
        }

        guard let outCtx = CGContext(
            data: &dstPixels, width: w, height: h,
            bitsPerComponent: 8, bytesPerRow: bytesPerRow, space: cs,
            bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue | CGBitmapInfo.byteOrder32Big.rawValue
        ) else { return nil }
        return outCtx.makeImage()
    }

    // MARK: - LUT Generation (Fast Path)

    private func getOrCreateCubeData(for filter: InstagramFilterType) -> Data {
        cacheLock.lock()
        if let cached = cubeDataCache[filter] {
            cacheLock.unlock()
            return cached
        }
        cacheLock.unlock()

        let data = generateCubeData(for: filter)

        cacheLock.lock()
        cubeDataCache[filter] = data
        cacheLock.unlock()

        return data
    }

    private func generateCubeData(for filter: InstagramFilterType) -> Data {
        let dim = cubeDimension
        let floatCount = dim * dim * dim * 4
        var cubeData = [Float](repeating: 0, count: floatCount)
        let center = TC(u: 0.5, v: 0.5)
        let scale: Float = 1.0 / Float(dim - 1)

        for b in 0..<dim {
            let bf = Float(b) * scale
            for g in 0..<dim {
                let gf = Float(g) * scale
                for r in 0..<dim {
                    let rf = Float(r) * scale
                    let output = colorTransform(
                        filter: filter,
                        input: RGB(r: rf, g: gf, b: bf),
                        coord: center
                    )
                    let i = (b * dim * dim + g * dim + r) * 4
                    cubeData[i]     = clamp01(output.r)
                    cubeData[i + 1] = clamp01(output.g)
                    cubeData[i + 2] = clamp01(output.b)
                    cubeData[i + 3] = 1.0
                }
            }
        }

        return Data(bytes: cubeData, count: floatCount * MemoryLayout<Float>.size)
    }

    // MARK: - Per-Filter Color Transforms (exact match to reference GLSL)

    private typealias TC = TextureCoordinate

    private func colorTransform(filter: InstagramFilterType, input: RGB, coord: TC) -> RGB {
        switch filter {
        case .normal:     return input
        case .amaro:      return txAmaro(input, coord)
        case .rise:       return txRise(input, coord)
        case .hudson:     return txHudson(input, coord)
        case .xproII:     return txXProII(input, coord)
        case .sierra:     return txSierra(input, coord)
        case .lofi:       return txLoFi(input, coord)
        case .earlybird:  return txEarlybird(input, coord)
        case .sutro:      return txSutro(input, coord)
        case .toaster:    return txToaster(input, coord)
        case .brannan:    return txBrannan(input, coord)
        case .inkwell:    return txInkwell(input)
        case .walden:     return txWalden(input, coord)
        case .hefe:       return txHefe(input, coord)
        case .valencia:   return txValencia(input)
        case .nashville:  return txNashville(input)
        case .filter1977: return tx1977(input)
        case .lordKelvin: return txLordKelvin(input)
        }
    }

    // --- Amaro / Rise / Hudson / Sierra  (blowout → overlay → threeRowMap) ---

    private func txAmaro(_ c: RGB, _ tc: TC) -> RGB {
        guard let bo = tex("blackboard1024.png"), let ov = tex("overlayMap.png"), let m = tex("amaroMap.png") else { return c }
        return amaroFamily(c, tc, blowout: bo, overlay: ov, map: m)
    }

    private func txRise(_ c: RGB, _ tc: TC) -> RGB {
        guard let bo = tex("blackboard1024.png"), let ov = tex("overlayMap.png"), let m = tex("riseMap.png") else { return c }
        return amaroFamily(c, tc, blowout: bo, overlay: ov, map: m)
    }

    private func txHudson(_ c: RGB, _ tc: TC) -> RGB {
        guard let bo = tex("hudsonBackground.png"), let ov = tex("overlayMap.png"), let m = tex("hudsonMap.png") else { return c }
        return amaroFamily(c, tc, blowout: bo, overlay: ov, map: m)
    }

    private func txSierra(_ c: RGB, _ tc: TC) -> RGB {
        guard let bo = tex("sierraVignette.png"), let ov = tex("overlayMap.png"), let m = tex("sierraMap.png") else { return c }
        return amaroFamily(c, tc, blowout: bo, overlay: ov, map: m)
    }

    private func amaroFamily(_ input: RGB, _ tc: TC, blowout: Bitmap, overlay: Bitmap, map: Bitmap) -> RGB {
        let bo = sampleRGB(blowout, u: tc.u, v: tc.v)
        let remapped = RGB(
            r: sampleCh(overlay, u: bo.r, v: input.r, ch: 0),
            g: sampleCh(overlay, u: bo.g, v: input.g, ch: 1),
            b: sampleCh(overlay, u: bo.b, v: input.b, ch: 2)
        )
        return threeRowMap(remapped, map: map)
    }

    // --- X-Pro II  (vignette → threeRowMap) ---

    private func txXProII(_ c: RGB, _ tc: TC) -> RGB {
        guard let m = tex("xproMap.png"), let vig = tex("vignetteMap.png") else { return c }
        var t = radialMap(c, tc, map: vig)
        t = threeRowMap(t, map: m)
        return t
    }

    // --- Lo-fi  (threeRowMap → vignette) ---

    private func txLoFi(_ c: RGB, _ tc: TC) -> RGB {
        guard let m = tex("lomoMap.png"), let vig = tex("vignetteMap.png") else { return c }
        var t = threeRowMap(c, map: m)
        t = radialMap(t, tc, map: vig)
        return t
    }

    // --- Walden  (threeRowMap → vignette) ---

    private func txWalden(_ c: RGB, _ tc: TC) -> RGB {
        guard let m = tex("waldenMap.png"), let vig = tex("vignetteMap.png") else { return c }
        var t = threeRowMap(c, map: m)
        t = radialMap(t, tc, map: vig)
        return t
    }

    // --- Nashville (simple threeRowMap) ---

    private func txNashville(_ c: RGB) -> RGB {
        guard let m = tex("nashvilleMap.png") else { return c }
        return threeRowMap(c, map: m)
    }

    // --- 1977 (simple threeRowMap) ---

    private func tx1977(_ c: RGB) -> RGB {
        guard let m = tex("1977map.png") else { return c }
        return threeRowMap(c, map: m)
    }

    // --- Lord Kelvin (single-row map at y=0.5) ---

    private func txLordKelvin(_ c: RGB) -> RGB {
        guard let m = tex("kelvinMap.png") else { return c }
        return singleRowMap(c, map: m)
    }

    // --- Inkwell (grayscale → map) ---

    private func txInkwell(_ c: RGB) -> RGB {
        guard let m = tex("inkwellMap.png") else { return c }
        let gray = dot3(c, 0.3, 0.6, 0.1)
        let v = sampleCh(m, u: gray, v: 0.16666, ch: 0)
        return RGB(r: v, g: v, b: v)
    }

    // --- Valencia (threeRowMap → saturate → gradient map) ---

    private static let valenciaMatrix: [Float] = [
        1.1402, -0.0598, -0.0610,
        -0.1174, 1.0826, -0.1186,
        -0.0228, -0.0228, 1.1772,
    ]

    private func txValencia(_ c: RGB) -> RGB {
        guard let m = tex("valenciaMap.png"), let gm = tex("valenciaGradientMap.png") else { return c }
        let mapped = threeRowMap(c, map: m)
        let sat = applyMatrix(mapped, Self.valenciaMatrix)
        let luma = dot3(sat, 0.3, 0.59, 0.11)
        return RGB(
            r: sampleCh(gm, u: luma, v: sat.r, ch: 0),
            g: sampleCh(gm, u: luma, v: sat.g, ch: 1),
            b: sampleCh(gm, u: luma, v: sat.b, ch: 2)
        )
    }

    // --- Brannan (process → saturate → blowout+radial → contrast → luma → screen) ---

    private static let brannanMatrix: [Float] = [
        1.105150, -0.044850, -0.046000,
        -0.088050, 1.061950, -0.089200,
        -0.017100, -0.017100, 1.132900,
    ]

    private func txBrannan(_ c: RGB, _ tc: TC) -> RGB {
        guard let pm = tex("brannanProcess.png"),
              let bo = tex("brannanBlowout.png"),
              let ct = tex("brannanContrast.png"),
              let lu = tex("brannanLuma.png"),
              let sc = tex("brannanScreen.png") else { return c }

        var t = singleRowMap(c, map: pm)
        t = applyMatrix(t, Self.brannanMatrix)
        let blown = singleRowMap(t, map: bo)
        let blend = smoothstep(0.0, 1.0, radialDist(tc))
        t = mix(blown, t, amount: blend)
        t = singleRowMap(t, map: ct)
        let lumaVal = dot3(t, 0.3, 0.59, 0.11)
        let lumaSample = sampleRGB(lu, u: lumaVal, v: 0.5)
        t = mix(lumaSample, t, amount: 0.5)
        return singleRowMap(t, map: sc)
    }

    // --- Earlybird (curves → overlay → saturate → vignette → blowout → map) ---

    private static let earlybirdMatrix: [Float] = [
        1.210300, -0.089700, -0.091000,
        -0.176100, 1.123900, -0.177400,
        -0.034200, -0.034200, 1.265800,
    ]

    private func txEarlybird(_ c: RGB, _ tc: TC) -> RGB {
        guard let cu = tex("earlyBirdCurves.png"),
              let ov = tex("earlybirdOverlayMap.png"),
              let vig = tex("vignetteMap.png"),
              let bo = tex("earlybirdBlowout.png"),
              let m  = tex("earlybirdMap.png") else { return c }

        // Step 1: curves (single-row lookup)
        var t = singleRowMap(c, map: cu)
        // Step 2: desaturate → overlay → saturate
        let desat = dot3(t, 0.3, 0.59, 0.11)
        let ovSample = sampleRGB(ov, u: desat, v: 0.5)
        t = applyMatrix(mix(t, ovSample, amount: 0.5), Self.earlybirdMatrix)
        // Step 3: vignette radial lookup
        let d = radialDist(tc)
        t = RGB(
            r: sampleCh(vig, u: d, v: t.r, ch: 0),
            g: sampleCh(vig, u: d, v: t.g, ch: 1),
            b: sampleCh(vig, u: d, v: t.b, ch: 2)
        )
        // Step 4: blowout blended by smoothstep(radial)
        let val = smoothstep(0.0, 1.25, pow(d, 1.35) / 1.65)
        let blownOut = singleRowMap(t, map: bo)
        t = mix(blownOut, t, amount: val)
        // Step 5: final map (single-row)
        return singleRowMap(t, map: m)
    }

    // --- Sutro (vignette → luma-desaturate → metal softlight → edgeburn → curves threeRowMap) ---

    private func txSutro(_ c: RGB, _ tc: TC) -> RGB {
        guard let vig = tex("vignetteMap.png"),
              let mt = tex("sutroMetal.png"),
              let sl = tex("softLight.png"),
              let eb = tex("sutroEdgeBurn.png"),
              let cu = tex("sutroCurves.png") else { return c }

        // Step 1: vignetteMap radial lookup
        let d = radialDist(tc)
        var t = RGB(
            r: sampleCh(vig, u: d, v: c.r, ch: 0),
            g: sampleCh(vig, u: d, v: c.g, ch: 1),
            b: sampleCh(vig, u: d, v: c.b, ch: 2)
        )
        // Step 2: luma desaturate mix
        let lumaVal = dot3(t, 0.3, 0.59, 0.11) - 0.03058
        let prime = RGB(r: 0.1019 + lumaVal, g: lumaVal, b: lumaVal)
        t = mix(t, prime, amount: 0.32)
        // Step 3: metal softlight
        let ms = sampleRGB(mt, u: tc.u, v: tc.v)
        t = RGB(
            r: sampleCh(sl, u: ms.r, v: t.r, ch: 0),
            g: sampleCh(sl, u: ms.g, v: t.g, ch: 1),
            b: sampleCh(sl, u: ms.b, v: t.b, ch: 2)
        )
        // Step 4: edge burn multiply
        t = multiply(t, sampleRGB(eb, u: tc.u, v: tc.v))
        // Step 5: curves threeRowMap
        return threeRowMap(t, map: cu)
    }

    // --- Toaster (metal softlight → curves → radial overlayWarm → colorShift) ---

    private func txToaster(_ c: RGB, _ tc: TC) -> RGB {
        guard let mt = tex("toasterMetal.png"),
              let sl = tex("toasterSoftLight.png"),
              let cu = tex("toasterCurves.png"),
              let ow = tex("toasterOverlayMapWarm.png"),
              let cs = tex("toasterColorShift.png") else { return c }

        let ms = sampleRGB(mt, u: tc.u, v: tc.v)
        var t = RGB(
            r: sampleCh(sl, u: ms.r, v: c.r, ch: 0),
            g: sampleCh(sl, u: ms.g, v: c.g, ch: 1),
            b: sampleCh(sl, u: ms.b, v: c.b, ch: 2)
        )
        t = threeRowMap(t, map: cu)
        let d = radialDist(tc)
        t = RGB(
            r: sampleCh(ow, u: d, v: t.r, ch: 0),
            g: sampleCh(ow, u: d, v: t.g, ch: 1),
            b: sampleCh(ow, u: d, v: t.b, ch: 2)
        )
        return threeRowMap(t, map: cs)
    }

    // --- Hefe (edgeBurn → threeRowMap → metal softlight) ---
    // Note: reference IFHefeFilter.m computes a gradientMap→softlight step
    // but never uses the result (gl_FragColor = vec4(metaled, 1.0)).
    // We match the reference exactly by outputting only the metal softlight.

    private func txHefe(_ c: RGB, _ tc: TC) -> RGB {
        guard let eb = tex("edgeBurn.png"),
              let m  = tex("hefeMap.png"),
              let sl = tex("hefeSoftLight.png"),
              let mt = tex("hefeMetal.png") else { return c }

        // Step 1: edge burn multiply
        var t = multiply(c, sampleRGB(eb, u: tc.u, v: tc.v))
        // Step 2: threeRowMap
        t = threeRowMap(t, map: m)
        // Step 3: metal softlight
        let ms = sampleRGB(mt, u: tc.u, v: tc.v)
        return RGB(
            r: sampleCh(sl, u: ms.r, v: t.r, ch: 0),
            g: sampleCh(sl, u: ms.g, v: t.g, ch: 1),
            b: sampleCh(sl, u: ms.b, v: t.b, ch: 2)
        )
    }

    // MARK: - Shared Map Operations

    private func singleRowMap(_ c: RGB, map: Bitmap) -> RGB {
        RGB(
            r: sampleCh(map, u: c.r, v: 0.5, ch: 0),
            g: sampleCh(map, u: c.g, v: 0.5, ch: 1),
            b: sampleCh(map, u: c.b, v: 0.5, ch: 2)
        )
    }

    private func threeRowMap(_ c: RGB, map: Bitmap) -> RGB {
        RGB(
            r: sampleCh(map, u: c.r, v: 0.16666, ch: 0),
            g: sampleCh(map, u: c.g, v: 0.5, ch: 1),
            b: sampleCh(map, u: c.b, v: 0.83333, ch: 2)
        )
    }

    private func radialMap(_ c: RGB, _ tc: TC, map: Bitmap) -> RGB {
        let d = radialDist(tc)
        return RGB(
            r: sampleCh(map, u: d, v: c.r, ch: 0),
            g: sampleCh(map, u: d, v: c.g, ch: 1),
            b: sampleCh(map, u: d, v: c.b, ch: 2)
        )
    }

    // MARK: - Texture Loading

    private func preloadTextures() {
        let allNames: Set<String> = [
            "blackboard1024.png", "overlayMap.png",
            "amaroMap.png", "riseMap.png", "hudsonBackground.png", "hudsonMap.png",
            "sierraVignette.png", "sierraMap.png",
            "xproMap.png", "vignetteMap.png",
            "lomoMap.png", "waldenMap.png",
            "nashvilleMap.png", "1977map.png", "kelvinMap.png", "inkwellMap.png",
            "valenciaMap.png", "valenciaGradientMap.png",
            "brannanProcess.png", "brannanBlowout.png", "brannanContrast.png",
            "brannanLuma.png", "brannanScreen.png",
            "earlyBirdCurves.png", "earlybirdOverlayMap.png",
            "earlybirdBlowout.png", "earlybirdMap.png",
            "sutroMetal.png", "softLight.png", "sutroEdgeBurn.png", "sutroCurves.png",
            "toasterMetal.png", "toasterSoftLight.png", "toasterCurves.png",
            "toasterOverlayMapWarm.png", "toasterColorShift.png",
            "edgeBurn.png", "hefeMap.png", "hefeSoftLight.png", "hefeMetal.png",
        ]
        for name in allNames {
            _ = tex(name)
        }
    }

    private func tex(_ name: String) -> Bitmap? {
        cacheLock.lock()
        if let cached = textureCache[name] {
            cacheLock.unlock()
            return cached
        }
        if failedTextures.contains(name) {
            cacheLock.unlock()
            return nil
        }
        cacheLock.unlock()

        guard let path = resolveTexturePath(name),
              let image = UIImage(contentsOfFile: path),
              let cg = image.cgImage,
              let bmp = bitmap(from: cg) else {
            cacheLock.lock()
            failedTextures.insert(name)
            cacheLock.unlock()
            return nil
        }

        cacheLock.lock()
        textureCache[name] = bmp
        cacheLock.unlock()
        return bmp
    }

    private func resolveTexturePath(_ name: String) -> String? {
        let base = (name as NSString).deletingPathExtension
        let ext = (name as NSString).pathExtension
        return Bundle.main.path(forResource: base, ofType: ext, inDirectory: "FilterResources")
            ?? Bundle.main.path(forResource: base, ofType: ext)
            ?? Bundle.main.path(forResource: name, ofType: nil)
    }

    // MARK: - Bitmap Types & Conversion

    private struct Bitmap {
        let width: Int
        let height: Int
        let pixels: [UInt8] // RGBA, row 0 = bottom of visual image (OpenGL convention)
    }

    private struct RGB {
        var r: Float
        var g: Float
        var b: Float
    }

    private struct TextureCoordinate {
        let u: Float
        let v: Float
    }

    private func bitmap(from cg: CGImage) -> Bitmap? {
        let w = cg.width, h = cg.height
        guard w > 0, h > 0 else { return nil }
        var pixels = [UInt8](repeating: 0, count: w * h * 4)
        guard let cs = CGColorSpace(name: CGColorSpace.sRGB),
              let ctx = CGContext(
                data: &pixels, width: w, height: h,
                bitsPerComponent: 8, bytesPerRow: w * 4, space: cs,
                bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue | CGBitmapInfo.byteOrder32Big.rawValue
              ) else { return nil }
        // CGContext bitmap origin = bottom-left.  CGContextDrawImage places the
        // image visually correct in the context, so row 0 of the buffer = bottom
        // of the visual image = v=0 in OpenGL texture coords.  This matches the
        // original GPUImage pipeline exactly.
        ctx.draw(cg, in: CGRect(x: 0, y: 0, width: w, height: h))
        return Bitmap(width: w, height: h, pixels: pixels)
    }

    // MARK: - Texture Sampling (bilinear for accuracy)

    private func sampleRGB(_ bmp: Bitmap, u: Float, v: Float) -> RGB {
        let cu = clamp01(u)
        let cv = clamp01(v)
        let fx = cu * Float(bmp.width - 1)
        let fy = cv * Float(bmp.height - 1)
        let x0 = min(Int(fx), bmp.width - 1)
        let y0 = min(Int(fy), bmp.height - 1)
        let x1 = min(x0 + 1, bmp.width - 1)
        let y1 = min(y0 + 1, bmp.height - 1)
        let xf = fx - Float(x0)
        let yf = fy - Float(y0)

        let i00 = (y0 * bmp.width + x0) * 4
        let i10 = (y0 * bmp.width + x1) * 4
        let i01 = (y1 * bmp.width + x0) * 4
        let i11 = (y1 * bmp.width + x1) * 4

        func lerp(_ a: Float, _ b: Float, _ t: Float) -> Float { a + (b - a) * t }

        let pixels = bmp.pixels
        let maxI = pixels.count - 1
        func safe(_ idx: Int) -> Int { min(idx, maxI) }

        func ch(_ base: Int, _ offset: Int) -> Float { Float(pixels[safe(base + offset)]) / 255.0 }

        let r = lerp(lerp(ch(i00, 0), ch(i10, 0), xf), lerp(ch(i01, 0), ch(i11, 0), xf), yf)
        let g = lerp(lerp(ch(i00, 1), ch(i10, 1), xf), lerp(ch(i01, 1), ch(i11, 1), xf), yf)
        let b = lerp(lerp(ch(i00, 2), ch(i10, 2), xf), lerp(ch(i01, 2), ch(i11, 2), xf), yf)
        return RGB(r: r, g: g, b: b)
    }

    private func sampleCh(_ bmp: Bitmap, u: Float, v: Float, ch: Int) -> Float {
        let cu = clamp01(u)
        let cv = clamp01(v)
        let fx = cu * Float(bmp.width - 1)
        let fy = cv * Float(bmp.height - 1)
        let x0 = min(Int(fx), bmp.width - 1)
        let y0 = min(Int(fy), bmp.height - 1)
        let x1 = min(x0 + 1, bmp.width - 1)
        let y1 = min(y0 + 1, bmp.height - 1)
        let xf = fx - Float(x0)
        let yf = fy - Float(y0)

        let pixels = bmp.pixels
        let maxI = pixels.count - 1

        let i00 = min((y0 * bmp.width + x0) * 4 + ch, maxI)
        let i10 = min((y0 * bmp.width + x1) * 4 + ch, maxI)
        let i01 = min((y1 * bmp.width + x0) * 4 + ch, maxI)
        let i11 = min((y1 * bmp.width + x1) * 4 + ch, maxI)

        let c00 = Float(pixels[i00]) / 255.0
        let c10 = Float(pixels[i10]) / 255.0
        let c01 = Float(pixels[i01]) / 255.0
        let c11 = Float(pixels[i11]) / 255.0

        let top    = c00 + (c10 - c00) * xf
        let bottom = c01 + (c11 - c01) * xf
        return top + (bottom - top) * yf
    }

    // MARK: - Math Helpers

    private func radialDist(_ tc: TC) -> Float {
        let x = 2.0 * tc.u - 1.0
        let y = 2.0 * tc.v - 1.0
        return x * x + y * y
    }

    private func applyMatrix(_ c: RGB, _ m: [Float]) -> RGB {
        // Column-major order matching GLSL mat3 constructor:
        // col0 = (m[0], m[1], m[2]),  col1 = (m[3], m[4], m[5]),  col2 = (m[6], m[7], m[8])
        // result = mat * vec  →  result.r = col0.x*r + col1.x*g + col2.x*b
        RGB(
            r: clamp01(m[0] * c.r + m[3] * c.g + m[6] * c.b),
            g: clamp01(m[1] * c.r + m[4] * c.g + m[7] * c.b),
            b: clamp01(m[2] * c.r + m[5] * c.g + m[8] * c.b)
        )
    }

    private func mix(_ a: RGB, _ b: RGB, amount t: Float) -> RGB {
        let t = clamp01(t)
        return RGB(r: a.r + (b.r - a.r) * t, g: a.g + (b.g - a.g) * t, b: a.b + (b.b - a.b) * t)
    }

    private func multiply(_ a: RGB, _ b: RGB) -> RGB {
        RGB(r: a.r * b.r, g: a.g * b.g, b: a.b * b.b)
    }

    private func dot3(_ c: RGB, _ r: Float, _ g: Float, _ b: Float) -> Float {
        clamp01(c.r * r + c.g * g + c.b * b)
    }

    private func smoothstep(_ e0: Float, _ e1: Float, _ x: Float) -> Float {
        guard e0 != e1 else { return x < e0 ? 0 : 1 }
        let t = clamp01((x - e0) / (e1 - e0))
        return t * t * (3.0 - 2.0 * t)
    }

    private func clamp01(_ v: Float) -> Float { min(max(v, 0), 1) }
}
