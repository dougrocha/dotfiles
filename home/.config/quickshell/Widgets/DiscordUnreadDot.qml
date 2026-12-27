import QtQuick
import qs.Constants

Canvas {
    id: root

    required property string source

    width: 24
    height: 24
    onSourceChanged: loadImage(source)
    onAvailableChanged: loadImage(source)
    onImageLoaded: requestPaint()
    onPaint: {
        const context = getContext("2d");
        context.reset();
        if (!isImageLoaded(source))
            return;
        context.drawImage(source, 0, 0, width, height);
        const pixel = context.getImageData(19, 4, 1, 1).data;
        context.clearRect(0, 0, width, height);
        if (pixel[0] < 200 || pixel[1] > 110 || pixel[2] > 110)
            return;
        context.fillStyle = Theme.danger;
        context.arc(width - 4, 4, 3, 0, Math.PI * 2);
        context.fill();
    }
}
