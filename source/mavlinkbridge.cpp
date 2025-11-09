#include "mavlinkbridge.h"
#include <QDebug>
#include <iostream>
#include <chrono>
#include <thread>
#include <atomic>

using namespace FireStorm;
// Global atomic flag to indicate if the program should exit
std::atomic<bool> should_exit{false};
using std::chrono::seconds;

MavLinkBridge::MavLinkBridge(QObject *parent)
    : QObject{parent}
{

}
void MavLinkBridge::connectToPx4Slot(QString ipAddress, int port)
{
    m_vehicleAddress = ipAddress;
    m_vehiclePort = port;
    if (m_connectTimerID > 0) {
        killTimer(m_connectTimerID);
        m_connectTimerID = 0;
    }
    connectToVehicle();
}
void MavLinkBridge::initSlot()
{
    m_mavsdk = new mavsdk::Mavsdk(mavsdk::Mavsdk::Configuration{mavsdk::ComponentType::GroundStation});
    // mavsdk::Mavsdk::ConnectionErrorHandle handle  = m_mavsdk->subscribe_connection_errors(MavLinkBridge::connectionErrorCallback);
    qDebug() << "HERE IN INIT" << __FUNCTION__ << __LINE__;
}
void MavLinkBridge::timerEvent(QTimerEvent *)
{
    qDebug() << "TIMER CONNECT TO REMOTE PX4 Device..." << __FILE_NAME__ << __LINE__;
    if (m_numOfAttempts >= m_maxNumOfAttempts) {
        qDebug() << "MAX ATTEMPS REACHED " << __FILE_NAME__ << __LINE__;
        killTimer(m_connectTimerID);
        m_connectTimerID = 0;
        m_numOfAttempts = 0;
        emit connectToVehicleStatus(false,"Failed to connect");

        return;
    }
    qDebug() << "\tTry again ..." << __FILE_NAME__ << __LINE__;
    getConnectedSystem();
}
void MavLinkBridge::getConnectedSystem()
{
    // Get the connected system
    qDebug() << "TRY TO GET SYSTEM...." <<__FILE_NAME__ << __LINE__;
    int numOfAttempts = 0;


    while (numOfAttempts < 3 && m_mavsdk->systems().size() == 0) {
        qDebug() << "NUM OF ATTEMPTS";

        std::this_thread::sleep_for(std::chrono::seconds(1));
        numOfAttempts++;
    }
    int numOfSystems =  m_mavsdk->systems().size();
    if (numOfSystems > 0) {
        auto system1 = m_mavsdk->first_autopilot(3.0);
        m_mavTelemetry =  new mavsdk::Telemetry{system1.value()};
        m_mavAction = new  mavsdk::Action{system1.value()};

        emit connectToVehicleStatus(true,"Connected");

        // Subscribe to battery updates

        m_mavTelemetry->subscribe_battery([this](mavsdk::Telemetry::Battery battery) {
            this->batteryCallback(battery);
        });

        // Instantiate the Telemetry plugin
        // We want to listen to the altitude of the drone at 1 Hz.
        const auto set_rate_result = m_mavTelemetry->set_rate_position(1.0);
        if (set_rate_result != mavsdk::Telemetry::Result::Success) {
            std::cerr << "Setting rate failed: " << set_rate_result << '\n';
            return;
        }

        m_mavTelemetry->subscribe_position([this](mavsdk::Telemetry::Position position) {
            this->positionUpdateCallback(position);
        });

        while (m_mavTelemetry->health_all_ok() != true) {
            std::cout << "Vehicle is getting ready to arm\n";
            std::this_thread::sleep_for(seconds(1));
        }

        // Arm vehicle
        std::cout << "Arming...\n";
        const mavsdk::Action::Result arm_result = m_mavAction->arm();

        if (arm_result != mavsdk::Action::Result::Success) {
            std::cerr << "Arming failed: " << arm_result << '\n';
        }


        // m_mavTelemetry->subscribe_health_all_ok([this](bool b) {
        //     this->healthAllUpdateCallback(b);
        // });




    }
    else {
        emit connectToVehicleStatus(false,"Failed to connect");
    }
}
void MavLinkBridge::tellPX4ToTakeOffSlot()
{
    qDebug() << "TAKE OFF SIGNAL RECEIVED  " << __FILE_NAME__ << __LINE__;
    if (!m_mavAction) {
        qWarning() << "Cannot take off as not initiated " << __FILE_NAME__ << __LINE__;
        return;
    }
    // landing always disarms so need to do this make sure we are armed
    // this is a blocking call
    const mavsdk::Action::Result arm_result = m_mavAction->arm();

    if (arm_result != mavsdk::Action::Result::Success) {
        std::cerr << "Arming failed: " << arm_result << '\n';
    }
    const mavsdk::Action::Result takeoff_result = m_mavAction->takeoff();
    if (takeoff_result != mavsdk::Action::Result::Success) {
        std::cerr << "Takeoff failed: " << takeoff_result << '\n';
    }
    else {
        qDebug() << "WE ARE TAKING OFF !!!!" << __FILE_NAME__ << __LINE__;
    }
}
void MavLinkBridge::tellPX4ToLandSlot()
{
    qDebug() << "LAND  SIGNAL RECEIVED  " << __FILE_NAME__ << __LINE__;
    if (!m_mavAction) {
        qWarning() << "Cannot land as not initiated " << __FILE_NAME__ << __LINE__;
        return;
    }
    const mavsdk::Action::Result land_result = m_mavAction->land();
    if (land_result != mavsdk::Action::Result::Success) {
        std::cerr << "Land failed: " << land_result << '\n';
        return;
    }
    else {
        qDebug() << "WE ARE LANDING OFF !!!!" << __FILE_NAME__ << __LINE__;
    }
}
void MavLinkBridge::connectToVehicle()
{
    bool connected = false;
    QString  statusString;
    // Figure out why we have to hardcode this as udp://localhost:port does not work
    // Not even for mavlink exmaples :(

    std::string url = "udpin://10.0.0.10:14550"; //  // + m_vehicleAddress.toStdString() + ":" + QString::number(m_vehiclePort).toStdString();
    mavsdk::ConnectionResult connection_result = m_mavsdk->Mavsdk::add_any_connection(url);
    if (connection_result != mavsdk::ConnectionResult::Success) {
        std::cerr << "Connection failed: " << connection_result << std::endl;
        emit connectToVehicleStatus(false,"Connection failed");
        return;

    }

    getConnectedSystem();
    // if (connection_result != m_connection_result) {
    //     m_connection_result = connection_result;

    //     switch(connection_result) {
    //     case mavsdk::ConnectionResult::Success:
    //         qDebug() << "CONNECTED TO  PX4  IS GOOD"  <<  __FILE__;
    //         statusString = "Connected";
    //         connected = true;
    //         if (m_connectTimerID > 0) {
    //             killTimer(m_connectTimerID);
    //             m_connectTimerID = 0;
    //             m_numOfAttempts = 0;
    //         }
    //         break;
    //     case mavsdk::ConnectionResult::Timeout:
    //         statusString = "Connection timed out";
    //         break;
    //     case mavsdk::ConnectionResult::SocketError:
    //         statusString = "Socket error";
    //         break;
    //     case mavsdk::ConnectionResult::BindError:
    //         statusString = "Bind error";
    //         break;
    //     case mavsdk::ConnectionResult::SocketConnectionError:
    //         statusString = "Socket connection error";
    //         break;
    //     case mavsdk::ConnectionResult::ConnectionError:
    //         statusString = "Connection error";
    //         break;
    //     case mavsdk::ConnectionResult::NotImplemented:
    //         statusString = "Not impemented";
    //         break;
    //     case mavsdk::ConnectionResult::SystemNotConnected:
    //         statusString = "System not connected";
    //         break;
    //     case mavsdk::ConnectionResult::SystemBusy:
    //         statusString = "System busy";
    //         break;
    //     case mavsdk::ConnectionResult::CommandDenied:
    //         statusString = "Command denied";
    //         break;
    //     case mavsdk::ConnectionResult::DestinationIpUnknown:
    //         statusString = "Destination IP unknown";
    //         break;
    //     case mavsdk::ConnectionResult::ConnectionsExhausted:
    //         statusString = "Connections exhausted";
    //         break;
    //     case mavsdk::ConnectionResult::ConnectionUrlInvalid:
    //         statusString = "Invalid url";
    //         break;
    //     case mavsdk::ConnectionResult::BaudrateUnknown:
    //         statusString = "Baudrate unknown";
    //         break;
    //     }
    //     if (m_connectTimerID == 0 && connection_result != mavsdk::ConnectionResult::Success) {
    //         m_connectTimerID = startTimer(500);
    //     }
    //     emit connectToVehicleStatus(connected,statusString);
    //}
}
//* TODO Implement error callback
void MavLinkBridge::connectionErrorCallback(mavsdk::Mavsdk::ConnectionError error)
{
    qWarning() << "Connection error " << error.error_description << __FILE_NAME__ << __LINE__;

}
void MavLinkBridge::batteryCallback(mavsdk::Telemetry::Battery battery)
{
    // std::cout << "Battery ID: " << battery.id << " \n"
    //           << "Battery Temp: " << battery.temperature_degc << " degc\n"
    //           << "Battery Voltage: " << battery.voltage_v << " v\n"
    //           << "Battery Current: " << battery.current_battery_a << " a\n"
    //           << "Battery Capacity Consumed: " << battery.capacity_consumed_ah << " ah\n"
    //           << "Battery Remaining Percent: " << battery.remaining_percent << " %\n"
    //           << "Battery Remaining Time: " << battery.time_remaining_s << " s\n"
    //           << "Battery Function: " << battery.battery_function << "\n"
    //           << std::endl;
    BatteryStatus batteryStatus(battery.remaining_percent,battery.current_battery_a,
                                battery.voltage_v );
    emit updateBatteryStatus(batteryStatus);
}
void MavLinkBridge::positionUpdateCallback(mavsdk::Telemetry::Position position)
{
    VehiclePosition vp;
    vp.latitude = position.latitude_deg;
    vp.longitude = position.longitude_deg;
    vp.altitude = position.relative_altitude_m;
    //* TODO Figure  out how to get velocity & heading
    emit updateVehicleTelemetry(vp);
}
void MavLinkBridge::healthAllUpdateCallback(bool bstatus)
{

    if (!bstatus) {
        qWarning() << "HEALTH UPDATE IS NOT OKAY" << __FILE__;
        return;
    }
    std::this_thread::sleep_for(std::chrono::seconds(1));

    const mavsdk::Action::Result arm_result = m_mavAction->arm();

    qDebug() << ">>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>. HAVE ARMED DRONE ";
    if (arm_result != mavsdk::Action::Result::Success) {
        std::cerr << "Arming failed: " << arm_result << '\n';
        return;

    }

    m_mavTelemetry->subscribe_health_all_ok([this](bool b) {
        this->healthAllUpdateCallback(b);
    });


    qDebug() << "************We are armed and ready**************" << __FILE_NAME__ << __LINE__;
}
