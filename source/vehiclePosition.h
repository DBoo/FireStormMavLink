/**
 *  \brief Simple data structure to hold vehicle postion attributes
 *         Passed from mavlink bridge to controller and then to GUI
 *

 */

#pragma once

#include <QQmlEngine>
namespace  FireStorm {
class VehiclePosition
{
    Q_GADGET
public:
    VehiclePosition() = default;
    double longitude = 0.0; //degress
    double latitude = 0.0 ; // degrees
    double altitude = 0.0;  // meters;
    double heading = 0.0;   // from north
    double airspeed = 0.0;  // m/sec
    Q_PROPERTY(double longitude  MEMBER longitude)
    Q_PROPERTY(double latitude  MEMBER latitude)
    Q_PROPERTY(int altitude  MEMBER altitude)
    Q_PROPERTY(int heading  MEMBER heading)
    Q_PROPERTY(int airspeed  MEMBER airspeed)
};
}
