#include "imageprovider.h"
using namespace FireStorm;
#include <QDebug>
ImageProvider::ImageProvider() :QQuickImageProvider(QQuickImageProvider::Pixmap)
{

}
QPixmap ImageProvider::requestPixmap(const QString &id, QSize *size, const QSize &requestedSize)
{
    // qDebug() << "GET IMAGE " << id << __FUNCTION__;
    QPixmap emptyPixmap;
    QStringList strList  = id.split(':');
    if (strList.count() < 2) {
        qWarning() << "Error unable to parse image foor battery image " << __FUNCTION__ << __LINE__;
        return emptyPixmap;

    }
    bool ok;
    int percentage = strList.at(1).toInt(&ok);
    if (!ok) {
        qWarning() << "Error unable to parse percent for battery image " << __FUNCTION__ << __LINE__;
        return emptyPixmap;
    }
    QString batteryIconStr = ":/icons/dark/";
    if (!m_useDarkTheme)
        batteryIconStr = ":/icons/light/";
    //* TODOO better space these
    if (percentage < 10)
        batteryIconStr.append("battery_0_bar.svg");
    else if (percentage < 15)
        batteryIconStr.append("battery_1_bar.svg");
    else if (percentage < 30)
        batteryIconStr.append("battery_2_bar.svg");
    else if (percentage < 40)
        batteryIconStr.append("battery_3_bar.svg");
    else if (percentage < 60)
        batteryIconStr.append("battery_4_bar.svg");
    else if (percentage < 70)
        batteryIconStr.append("battery_5_bar.svg");
    else if (percentage < 85)
        batteryIconStr.append("battery_6_bar.svg");
    else
        batteryIconStr.append("battery_full.svg");

    // Fix this to be more robust with icon size
    int height = 50;
    int width =  36;
    if (size)
        *size = QSize(width, height);
    QPixmap pixmap(batteryIconStr);
    QPixmap returnPixmap  = pixmap.scaledToHeight(height);
    return returnPixmap;
}
void ImageProvider::setUseDarkTheme(bool b)
{
    // qDebug() << "USE DARK THEM SET HERE" << b;
    m_useDarkTheme = b;
}
