precision highp float;

varying vec2 textureCoordinate;
varying vec2 videoCoordinate;

uniform sampler2D picture;

uniform sampler2D cdf;
uniform bool starlightIsEnabled;
uniform float starlightGlphaVlending;
vec4 applyStarlight(vec4 color) {
    return color;
}
vec4 filter(vec4 color) {

    return color;
    
}void main()
{
    vec4 color = texture2D(picture, videoCoordinate);
    
    if (starlightIsEnabled) {
        color = applyStarlight(color);
    }
    
    color = filter(color);
    color.a = starlightGlphaVlending;
    
    gl_FragColor = color;
}


