#include "controller.h"
#include <QColor>

using namespace FireStorm;

// Refactor, Do not need colors here as should be known only in QML
QColor Controller::s_statusColors[] = {QColor("red"),QColor("green")};

Controller::Controller(QObject *parent)
    : QObject{parent}
{

}
void Controller::init()
{
    m_px4IPAddress = m_settings.value("PX4IpAddress","127.0.0.1").toString();
    m_px4Port =  m_settings.value("PX4Port",14540).toInt();
}
Controller::ConnectionStatus Controller::connectionStatus() const
{
    return m_connectionStatus;
}
void Controller::setConnectionStatus(const ConnectionStatus &newConnectionStatus)
{
    if (m_connectionStatus == newConnectionStatus)
        return;
    QColor statusColor = s_statusColors[newConnectionStatus];
    m_connectionStatus = newConnectionStatus;
    emit connectionStatusChanged();
    setConnectionColor(statusColor);
}
QColor Controller::connectionColor() const
{
    return m_connectionColor;
}
void Controller::setConnectionColor(const QColor &newConnectionColor)
{
    if (m_connectionColor == newConnectionColor)
        return;
    m_connectionColor = newConnectionColor;
    emit connectionColorChanged();
}

//* slot connected to backend
void Controller::connectToVehicleStatusSlot(bool status, QString message)
{
    ConnectionStatus cs  = ConnectionStatus::NotConnected;
    if(status) {
        cs = ConnectionStatus::Connected;
        setConnectionStatus(cs);
    }
}
void Controller::connectToPX4(QString ipAddress,int portNum)
{
    if (m_px4IPAddress != ipAddress) {
        setPx4IPAddress(ipAddress);
    }
    if (m_px4Port != portNum) {
        setPx4Port(portNum);
    }
    emit backendConnectToPX4(ipAddress,portNum);
}
 void Controller::takeOff()
{
     emit tellPX4ToTakeOff();
}
 void Controller::land()
 {
     emit tellPX4ToLand();
 }
int Controller::px4Port() const
{
    return m_px4Port;
}
void Controller::setPx4Port(int newPx4Port)
{
    if (m_px4Port == newPx4Port)
        return;
    m_px4Port = newPx4Port;
    m_settings.setValue("PX4Port",newPx4Port);
    emit px4PortChanged();
}
QString Controller::px4IPAddress() const
{
    return m_px4IPAddress;
}
void Controller::setPx4IPAddress(const QString &newPx4IPAddress)
{
    if (m_px4IPAddress == newPx4IPAddress)
        return;
    m_px4IPAddress = newPx4IPAddress;
    m_settings.setValue("PX4IpAddress",newPx4IPAddress);
    emit px4IPAddressChanged();
}
void Controller::updateBatteryStatusSlot(BatteryStatus newBatteryStatus)
{
    //* For now just look at percent, later add == operator
    //qDebug() << "BATTERY STATUS CHANGED" << __FILE__ << __LINE__;

    if (m_batteryStatus.m_percent != newBatteryStatus.m_percent) {
        m_batteryStatus = newBatteryStatus;
        emit batteryStatusChanged();
    }
}
void Controller::updateVehicleTelemetrySlot(VehiclePosition vp)
{
    //* For now just look at percent, later add == operator
    // qDebug() << "Vehicle Position CHANGED" << __FILE__ << __LINE__;
    setVehiclePostion(vp);
}

VehiclePosition Controller::vehiclePostion() const
{
    return m_vehiclePostion;
}
void Controller::setVehiclePostion(const VehiclePosition &newVehiclePostion)
{
    //* TODO come up with operator == so we can do this check easy and more complete
    // if (m_vehiclePostion == newVehiclePostion)
    //     return;
    if ((newVehiclePostion.latitude == m_vehiclePostion.latitude) && newVehiclePostion.longitude == m_vehiclePostion.longitude)
        return;

    m_vehiclePostion = newVehiclePostion;
    emit vehiclePostionChanged();
}
BatteryStatus Controller::batteryStatus() const
{
    return m_batteryStatus;
}
void Controller::setBatteryStatus(const BatteryStatus &newBatteryStatus)
{
 // dont really need this as done above in updateBatteryStatusSlot
}
