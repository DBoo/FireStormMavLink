/**
 *  \brief Communication using MAVLINK SDK
 *         Designed to run in seperate QThread
 *
 *  Uses Mavlink SDK to establish a UTP connection to <b>PX4 Simulator <</b>. Data read in
 *  from simulator is parsed and send to QML via Qt's signals and slots
 */
#pragma once

#include <QObject>
#include <mavsdk.h>
#include <mavsdk/plugins/telemetry/telemetry.h>
#include <mavsdk/plugins/action/action.h>
#include "BatteryStatus.h"
#include "vehiclePosition.h"
namespace  FireStorm {

class MavLinkBridge : public QObject
{
    Q_OBJECT
public:
    explicit MavLinkBridge(QObject *parent = nullptr);
protected:
    void timerEvent(QTimerEvent *);
public slots:
    void initSlot();
    void connectToPx4Slot(QString ipAddress, int port);
    void tellPX4ToTakeOffSlot();
    void tellPX4ToLandSlot();
signals:
    void connectToVehicleStatus(bool, QString message);
    void updateBatteryStatus(BatteryStatus);
    void updateVehicleTelemetry(VehiclePosition);
private:
    void connectToVehicle();
    void getConnectedSystem();
    static void connectionErrorCallback(mavsdk::Mavsdk::ConnectionError error);
    void batteryCallback(mavsdk::Telemetry::Battery battery);
    void positionUpdateCallback(mavsdk::Telemetry::Position position);
    void healthAllUpdateCallback(bool);
    QString m_vehicleAddress;
    qint32  m_vehiclePort;
    qint32  m_connectTimerID = 0;
    qint32  m_numOfAttempts;
    const  int m_maxNumOfAttempts = 10;
    mavsdk::Mavsdk *m_mavsdk = nullptr;
    mavsdk::Action *m_mavAction= nullptr;
    mavsdk::Telemetry *m_mavTelemetry = nullptr;

    mavsdk::Mavsdk::ConnectionErrorCallback m_error_callback;

    mavsdk::ConnectionResult m_connection_result = mavsdk::ConnectionResult::SystemNotConnected;
};
}

