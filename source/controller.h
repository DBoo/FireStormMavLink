/**
 *  \file controller.h
 *  \brief Main C++ interface to QML GUI
 *         All business logic goes here
 *
 *  QML binds to Controller properties.  On the back end the Controller manages a working thread
 *  that communicates with the PX4 Simulator using the MAVLink API
 */
#pragma once

#include <QObject>
#include <QColor>
#include <QSettings>
#include "BatteryStatus.h"
#include "vehiclePosition.h"

namespace  FireStorm {

class Controller : public QObject
{
    Q_OBJECT
public:
    explicit Controller(QObject *parent = nullptr);
    enum ConnectionStatus {
        NotConnected = 0,
        Connected,
        NumOfStatusTypes
    };
    Q_ENUM (ConnectionStatus);
    Q_INVOKABLE void connectToPX4(QString ipAddress,int port);
    Q_INVOKABLE void takeOff();
    Q_INVOKABLE void land();
    ConnectionStatus connectionStatus() const;
    void setConnectionStatus(const ConnectionStatus &newConnectionStatus);

    QColor connectionColor() const;
    void setConnectionColor(const QColor &newConnectionColor);

    QString px4IPAddress() const;
    void setPx4IPAddress(const QString &newPx4IPAddress);

    int px4Port() const;
    void setPx4Port(int newPx4Port);
    void init();
    BatteryStatus batteryStatus() const;
    void setBatteryStatus(const BatteryStatus &newBatteryStatus);

    VehiclePosition vehiclePostion() const;
    void setVehiclePostion(const VehiclePosition &newVehiclePostion);

signals:
    void connectionStatusChanged();
    void connectionColorChanged();
    void px4IPAddressChanged();
    void px4PortChanged();
    void backendConnectToPX4(QString ipAddress, int port);  /*!< notify MavLink Bridge */
    void tellPX4ToTakeOff(); /*!< notify MavLink Bridge */
    void tellPX4ToLand(); /*!< notify MavLink Bridge */
    void batteryStatusChanged();

    void vehiclePostionChanged();

public slots:
    void connectToVehicleStatusSlot(bool, QString statusMessage);
    void updateBatteryStatusSlot(BatteryStatus);        /*!< Connected to mavlink bridge */
    void updateVehicleTelemetrySlot(VehiclePosition);   /*!< Connected to mavlink bridge */

private:
    static QColor s_statusColors[ConnectionStatus::NumOfStatusTypes];
    QSettings m_settings; /*!< Used to save & restore */
    ConnectionStatus m_connectionStatus = ConnectionStatus::NotConnected;

    QString m_px4IPAddress = "127.0.0.1"; /*!< UDP IP Address of PX4 device */
    int     m_px4Port = 14540; /*!< UDP Port Address  for PX4 device */
    QColor m_connectionColor = s_statusColors[ConnectionStatus::NotConnected];
    BatteryStatus m_batteryStatus;
    VehiclePosition m_vehiclePostion;

    Q_PROPERTY(ConnectionStatus connectionStatus READ connectionStatus WRITE setConnectionStatus NOTIFY connectionStatusChanged FINAL)
    Q_PROPERTY(QColor connectionColor READ connectionColor WRITE setConnectionColor NOTIFY connectionColorChanged FINAL)
    Q_PROPERTY(QString px4IPAddress READ px4IPAddress WRITE setPx4IPAddress NOTIFY px4IPAddressChanged FINAL)
    Q_PROPERTY(int px4Port READ px4Port WRITE setPx4Port NOTIFY px4PortChanged FINAL)

    Q_PROPERTY(BatteryStatus batteryStatus READ batteryStatus WRITE setBatteryStatus NOTIFY batteryStatusChanged FINAL)
    Q_PROPERTY(VehiclePosition vehiclePostion READ vehiclePostion WRITE setVehiclePostion NOTIFY vehiclePostionChanged FINAL)
};
}
