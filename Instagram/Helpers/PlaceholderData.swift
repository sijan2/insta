import UIKit

struct PlaceholderData {

    // MARK: - Profile Data

    struct UserProfile {
        let username: String
        let displayName: String
        let bio: String
        let website: String
        let postsCount: Int
        let followersCount: Int
        let followingCount: Int
        let avatarColor: UIColor
        var userId: Int64?
        var avatarURL: String?
    }

    static let mainProfile = UserProfile(
        username: "Instagram",
        displayName: "Instagram",
        bio: "Photos straight from Instagram HQ!",
        website: "http://instagram.com",
        postsCount: 177,
        followersCount: 6_400_000,
        followingCount: 0,
        avatarColor: UIColor(red: 0.55, green: 0.36, blue: 0.64, alpha: 1.0)
    )

    // MARK: - Sample Usernames

    static let usernames = [
        "natgeo", "travel_diaries", "foodie_nyc", "urban_explorer",
        "sunset.lover", "coffee.and.cameras", "streetphoto_bw",
        "wanderlust_ig", "analog_feels", "vintage_vibes",
        "golden_hour", "city_grammer", "the_artsy_lens"
    ]

    // MARK: - Sample Captions

    static let captions = [
        "Golden hour never disappoints",
        "Lost in the city streets",
        "Coffee first, everything else later",
        "Sunday vibes",
        "Chasing light and shadows",
        "The world is beautiful if you look closely",
        "Another day, another adventure",
        "Vintage feels",
        "Making memories one frame at a time",
        "This view though"
    ]

    // MARK: - Mock Posts

    struct FeedPost {
        let username: String
        let avatarColor: UIColor
        let photoColor: UIColor
        let caption: String
        let likesCount: Int
        let commentsCount: Int
        let timeAgo: String
        let location: String?
        var id: String?
        var userId: Int64?
        var avatarURL: String?
        var photoURL: String?
        var mediaId: String?
    }

    // MARK: - Placeholder CDN Image URLs

    static let midjourneyImageURLs: [String] = [
        "https://images.unsplash.com/photo-1511379938547-c1f69419868d?auto=format&fit=crop&w=1200&q=80",
        "https://images.unsplash.com/photo-1500530855697-b586d89ba3ee?auto=format&fit=crop&w=1200&q=80",
        "https://images.unsplash.com/photo-1507525428034-b723cf961d3e?auto=format&fit=crop&w=1200&q=80",
        "https://images.unsplash.com/photo-1493246507139-91e8fad9978e?auto=format&fit=crop&w=1200&q=80",
        "https://images.unsplash.com/photo-1493612276216-ee3925520721?auto=format&fit=crop&w=1200&q=80",
        "https://images.unsplash.com/photo-1494253109108-2e30c049369b?auto=format&fit=crop&w=1200&q=80",
        "https://images.unsplash.com/photo-1470770903676-69b98201ea1c?auto=format&fit=crop&w=1200&q=80",
        "https://images.unsplash.com/photo-1441974231531-c6227db76b6e?auto=format&fit=crop&w=1200&q=80",
        "https://images.unsplash.com/photo-1472214103451-9374bd1c798e?auto=format&fit=crop&w=1200&q=80",
        "https://images.unsplash.com/photo-1465146344425-f00d5f5c8f07?auto=format&fit=crop&w=1200&q=80",
        "https://images.unsplash.com/photo-1433086966358-54859d0ed716?auto=format&fit=crop&w=1200&q=80",
        "https://images.unsplash.com/photo-1506744038136-46273834b3fb?auto=format&fit=crop&w=1200&q=80",
        "https://images.unsplash.com/photo-1501854140801-50d01698950b?auto=format&fit=crop&w=1200&q=80",
        "https://images.unsplash.com/photo-1501785888041-af3ef285b470?auto=format&fit=crop&w=1200&q=80",
        "https://images.unsplash.com/photo-1448375240586-882707db888b?auto=format&fit=crop&w=1200&q=80",
        "https://images.unsplash.com/photo-1469474968028-56623f02e42e?auto=format&fit=crop&w=1200&q=80",
        "https://images.unsplash.com/photo-1499092346589-b9b6be3e94b2?auto=format&fit=crop&w=1200&q=80",
        "https://images.unsplash.com/photo-1500534314209-a25ddb2bd429?auto=format&fit=crop&w=1200&q=80",
        "https://images.unsplash.com/photo-1511884642898-4c92249e20b6?auto=format&fit=crop&w=1200&q=80",
        "https://images.unsplash.com/photo-1510784722466-f2aa9c52fff6?auto=format&fit=crop&w=1200&q=80",
    ]

    /// Returns a shuffled copy of midjourneyImageURLs for random display
    static func randomizedImageURLs() -> [String] {
        return midjourneyImageURLs.shuffled()
    }

    static func generateExploreImageURLs(seed: String, startIndex: Int, count: Int) -> [String] {
        guard count > 0 else { return [] }

        return (startIndex..<(startIndex + count)).map { index in
            let itemSeed = "\(seed)-\(index)"
            return "https://picsum.photos/seed/\(itemSeed)/720/720"
        }
    }

    /// Generates a unique predictive ID based on the image URL hash and current timestamp
    static func generateUniqueId(for index: Int) -> String {
        let timestamp = Int(Date().timeIntervalSince1970 * 1000)
        let hash = abs("\(index)-\(timestamp)".hashValue)
        return String(format: "%08x-%04x-%04x-%04x-%012x",
                      UInt32(hash & 0xFFFFFFFF),
                      UInt16((hash >> 32) & 0xFFFF),
                      UInt16(0x4000 | ((hash >> 48) & 0x0FFF)),
                      UInt16(0x8000 | ((hash >> 60) & 0x3FFF)),
                      UInt64(abs("\(timestamp)-\(index)".hashValue) & 0xFFFFFFFFFFFF))
    }

    static let feedPosts: [FeedPost] = {
        let shuffled = midjourneyImageURLs.shuffled()
        return [
            FeedPost(
                username: "shieh_y",
                avatarColor: UIColor(red: 0.45, green: 0.55, blue: 0.40, alpha: 1.0),
                photoColor: UIColor(red: 0.55, green: 0.65, blue: 0.40, alpha: 1.0),
                caption: "Golden hour in the wheat fields",
                likesCount: 1229,
                commentsCount: 42,
                timeAgo: "4w",
                location: nil,
                id: generateUniqueId(for: 0),
                photoURL: shuffled[0]
            ),
            FeedPost(
                username: "yukozhan",
                avatarColor: UIColor(red: 0.95, green: 0.77, blue: 0.06, alpha: 1.0),
                photoColor: UIColor(red: 0.20, green: 0.60, blue: 0.86, alpha: 1.0),
                caption: "Luxury editorial aesthetic",
                likesCount: 12453,
                commentsCount: 342,
                timeAgo: "2h",
                location: nil,
                id: generateUniqueId(for: 1),
                photoURL: shuffled[1]
            ),
            FeedPost(
                username: "maryna_rein",
                avatarColor: UIColor(red: 0.90, green: 0.30, blue: 0.24, alpha: 1.0),
                photoColor: UIColor(red: 0.94, green: 0.50, blue: 0.22, alpha: 1.0),
                caption: "A dragonfly resting on freckled skin",
                likesCount: 8921,
                commentsCount: 156,
                timeAgo: "4h",
                location: nil,
                id: generateUniqueId(for: 2),
                photoURL: shuffled[2]
            ),
            FeedPost(
                username: "mary.anotherland",
                avatarColor: UIColor(red: 0.30, green: 0.69, blue: 0.31, alpha: 1.0),
                photoColor: UIColor(red: 0.61, green: 0.15, blue: 0.07, alpha: 1.0),
                caption: "Phone booth conversations",
                likesCount: 3456,
                commentsCount: 89,
                timeAgo: "6h",
                location: nil,
                id: generateUniqueId(for: 3),
                photoURL: shuffled[3]
            ),
            FeedPost(
                username: "ind.dante",
                avatarColor: UIColor(red: 0.40, green: 0.40, blue: 0.42, alpha: 1.0),
                photoColor: UIColor(red: 0.46, green: 0.53, blue: 0.60, alpha: 1.0),
                caption: "Mediterranean coastline at golden hour",
                likesCount: 5678,
                commentsCount: 201,
                timeAgo: "8h",
                location: "Mediterranean Sea",
                id: generateUniqueId(for: 4),
                photoURL: shuffled[4]
            ),
            FeedPost(
                username: "mayadan",
                avatarColor: UIColor(red: 0.96, green: 0.49, blue: 0.37, alpha: 1.0),
                photoColor: UIColor(red: 0.98, green: 0.74, blue: 0.18, alpha: 1.0),
                caption: "Sumi-e ink painting vibes",
                likesCount: 7890,
                commentsCount: 134,
                timeAgo: "10h",
                location: nil,
                id: generateUniqueId(for: 5),
                photoURL: shuffled[5]
            ),
            FeedPost(
                username: "yandada123",
                avatarColor: UIColor(red: 0.47, green: 0.33, blue: 0.28, alpha: 1.0),
                photoColor: UIColor(red: 0.55, green: 0.41, blue: 0.33, alpha: 1.0),
                caption: "Late night dessert shop nostalgia",
                likesCount: 2345,
                commentsCount: 67,
                timeAgo: "12h",
                location: "Hong Kong",
                id: generateUniqueId(for: 6),
                photoURL: shuffled[6]
            ),
            FeedPost(
                username: "nadzeya",
                avatarColor: UIColor(red: 0.55, green: 0.36, blue: 0.64, alpha: 1.0),
                photoColor: UIColor(red: 0.85, green: 0.65, blue: 0.13, alpha: 1.0),
                caption: "Mint cookies flat-lay",
                likesCount: 4521,
                commentsCount: 98,
                timeAgo: "14h",
                location: nil,
                id: generateUniqueId(for: 7),
                photoURL: shuffled[7]
            ),
            FeedPost(
                username: "pixmax",
                avatarColor: UIColor(red: 0.13, green: 0.55, blue: 0.69, alpha: 1.0),
                photoColor: UIColor(red: 0.80, green: 0.36, blue: 0.36, alpha: 1.0),
                caption: "Etching colorized abstractions",
                likesCount: 6734,
                commentsCount: 178,
                timeAgo: "16h",
                location: nil,
                id: generateUniqueId(for: 8),
                photoURL: shuffled[8]
            ),
            FeedPost(
                username: "lasesana_1",
                avatarColor: UIColor(red: 0.85, green: 0.65, blue: 0.13, alpha: 1.0),
                photoColor: UIColor(red: 0.28, green: 0.47, blue: 0.33, alpha: 1.0),
                caption: "Watercolor bee with floral patterns",
                likesCount: 3891,
                commentsCount: 112,
                timeAgo: "18h",
                location: nil,
                id: generateUniqueId(for: 9),
                photoURL: shuffled[9]
            ),
            FeedPost(
                username: "king3dys",
                avatarColor: UIColor(red: 0.22, green: 0.40, blue: 0.65, alpha: 1.0),
                photoColor: UIColor(red: 0.50, green: 0.70, blue: 0.50, alpha: 1.0),
                caption: "First signs of spring",
                likesCount: 9123,
                commentsCount: 256,
                timeAgo: "20h",
                location: nil,
                id: generateUniqueId(for: 10),
                photoURL: shuffled[10]
            ),
            FeedPost(
                username: "olofhammar",
                avatarColor: UIColor(red: 0.65, green: 0.55, blue: 0.40, alpha: 1.0),
                photoColor: UIColor(red: 0.75, green: 0.45, blue: 0.55, alpha: 1.0),
                caption: "Vintage Canon Super 8 still life",
                likesCount: 5210,
                commentsCount: 145,
                timeAgo: "1d",
                location: nil,
                id: generateUniqueId(for: 11),
                photoURL: shuffled[11]
            ),
        ]
    }()

    // MARK: - Activity Items

    struct ActivityItem {
        let username: String
        let avatarColor: UIColor
        let action: String
        let timeAgo: String
        let thumbnailColor: UIColor?
    }

    static let activityItems: [ActivityItem] = [
        ActivityItem(username: "natgeo", avatarColor: UIColor(red: 0.95, green: 0.77, blue: 0.06, alpha: 1.0), action: "liked your photo.", timeAgo: "1h", thumbnailColor: UIColor(red: 0.20, green: 0.60, blue: 0.86, alpha: 1.0)),
        ActivityItem(username: "travel_diaries", avatarColor: UIColor(red: 0.90, green: 0.30, blue: 0.24, alpha: 1.0), action: "started following you.", timeAgo: "2h", thumbnailColor: nil),
        ActivityItem(username: "foodie_nyc", avatarColor: UIColor(red: 0.30, green: 0.69, blue: 0.31, alpha: 1.0), action: "commented: \"Amazing shot!\"", timeAgo: "3h", thumbnailColor: UIColor(red: 0.94, green: 0.50, blue: 0.22, alpha: 1.0)),
        ActivityItem(username: "urban_explorer", avatarColor: UIColor(red: 0.40, green: 0.40, blue: 0.42, alpha: 1.0), action: "liked your photo.", timeAgo: "4h", thumbnailColor: UIColor(red: 0.46, green: 0.53, blue: 0.60, alpha: 1.0)),
        ActivityItem(username: "sunset.lover", avatarColor: UIColor(red: 0.96, green: 0.49, blue: 0.37, alpha: 1.0), action: "mentioned you in a comment.", timeAgo: "5h", thumbnailColor: UIColor(red: 0.98, green: 0.74, blue: 0.18, alpha: 1.0)),
        ActivityItem(username: "streetphoto_bw", avatarColor: UIColor(red: 0.30, green: 0.30, blue: 0.30, alpha: 1.0), action: "started following you.", timeAgo: "6h", thumbnailColor: nil),
        ActivityItem(username: "wanderlust_ig", avatarColor: UIColor(red: 0.20, green: 0.60, blue: 0.46, alpha: 1.0), action: "liked your photo.", timeAgo: "8h", thumbnailColor: UIColor(red: 0.55, green: 0.41, blue: 0.33, alpha: 1.0)),
        ActivityItem(username: "analog_feels", avatarColor: UIColor(red: 0.78, green: 0.64, blue: 0.50, alpha: 1.0), action: "commented: \"Love the tones!\"", timeAgo: "10h", thumbnailColor: UIColor(red: 0.61, green: 0.15, blue: 0.07, alpha: 1.0)),
    ]

    // MARK: - Photo Grid Colors

    static let photoGridColors: [UIColor] = [
        UIColor(red: 0.20, green: 0.60, blue: 0.86, alpha: 1.0),
        UIColor(red: 0.94, green: 0.50, blue: 0.22, alpha: 1.0),
        UIColor(red: 0.30, green: 0.69, blue: 0.31, alpha: 1.0),
        UIColor(red: 0.61, green: 0.15, blue: 0.07, alpha: 1.0),
        UIColor(red: 0.46, green: 0.53, blue: 0.60, alpha: 1.0),
        UIColor(red: 0.98, green: 0.74, blue: 0.18, alpha: 1.0),
        UIColor(red: 0.55, green: 0.41, blue: 0.33, alpha: 1.0),
        UIColor(red: 0.55, green: 0.36, blue: 0.64, alpha: 1.0),
        UIColor(red: 0.90, green: 0.30, blue: 0.24, alpha: 1.0),
        UIColor(red: 0.20, green: 0.29, blue: 0.37, alpha: 1.0),
        UIColor(red: 0.96, green: 0.49, blue: 0.37, alpha: 1.0),
        UIColor(red: 0.18, green: 0.50, blue: 0.45, alpha: 1.0),
        UIColor(red: 0.85, green: 0.65, blue: 0.13, alpha: 1.0),
        UIColor(red: 0.40, green: 0.23, blue: 0.52, alpha: 1.0),
        UIColor(red: 0.74, green: 0.21, blue: 0.18, alpha: 1.0),
        UIColor(red: 0.13, green: 0.55, blue: 0.69, alpha: 1.0),
        UIColor(red: 0.80, green: 0.36, blue: 0.36, alpha: 1.0),
        UIColor(red: 0.28, green: 0.47, blue: 0.33, alpha: 1.0),
        UIColor(red: 0.90, green: 0.58, blue: 0.15, alpha: 1.0),
        UIColor(red: 0.42, green: 0.35, blue: 0.55, alpha: 1.0),
        UIColor(red: 0.22, green: 0.40, blue: 0.65, alpha: 1.0),
        UIColor(red: 0.65, green: 0.55, blue: 0.40, alpha: 1.0),
        UIColor(red: 0.50, green: 0.70, blue: 0.50, alpha: 1.0),
        UIColor(red: 0.75, green: 0.45, blue: 0.55, alpha: 1.0),
    ]

    static func formatCount(_ count: Int) -> String {
        if count >= 1_000_000 {
            let value = Double(count) / 1_000_000
            if value == floor(value) {
                return String(format: "%.0fm", value)
            }
            return String(format: "%.1fm", value)
        } else if count >= 10_000 {
            return String(format: "%.1fk", Double(count) / 1_000)
        } else if count >= 1_000 {
            let formatter = NumberFormatter()
            formatter.numberStyle = .decimal
            return formatter.string(from: NSNumber(value: count)) ?? "\(count)"
        }
        return "\(count)"
    }
}
