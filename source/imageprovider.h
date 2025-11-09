#pragma once
/**
 *  \file imageprovider.h
 *  \brief Provides Battery icons to QML
 *   Need to expand this to provide all icons that might change like battery
 *   TODO come up with a way to add color. eg red battery when below 10*
 */
#include <QQuickImageProvider>
#include <QImage>

namespace  FireStorm {
class ImageProvider : public QQuickImageProvider
{
    Q_OBJECT
public:
    ImageProvider();
    Q_INVOKABLE void setUseDarkTheme(bool); /*!< Callable from QML */
    QPixmap requestPixmap(const QString &id, QSize *size, const QSize &requestedSize) override;
private:
    bool m_useDarkTheme = true;
};
}

