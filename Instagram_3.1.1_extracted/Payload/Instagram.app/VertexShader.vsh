attribute vec4 position;
attribute vec2 inputTextureCoordinate;
attribute vec2 inputPhotoCoordinate;

varying vec2 textureCoordinate;
varying vec2 videoCoordinate;

void main()
{
    gl_Position = position;
    textureCoordinate = inputTextureCoordinate.xy;
    videoCoordinate = inputPhotoCoordinate.xy;
}
