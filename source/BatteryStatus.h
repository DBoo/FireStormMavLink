#pragma once
/**
 *  \brief Pass Battery Status from backend to controller and to GUI
 *  Trivial battery attributes for now
 */
#include <QObject>

namespace  FireStorm {
class BatteryStatus {
    Q_GADGET
public:
    BatteryStatus() = default;
    BatteryStatus(float percent, float current,float voltage):
        m_percent{percent},m_current{current},m_voltage{voltage}
    {}
    float m_percent = 50.0;
    float m_current = 0.0;
    float m_voltage = 0.0;
    float percent() const;
private:
    Q_PROPERTY(float percent MEMBER m_percent CONSTANT FINAL)
    Q_PROPERTY(float current MEMBER m_current CONSTANT FINAL)
    Q_PROPERTY(float voltage MEMBER m_voltage CONSTANT FINAL)
};

} // end namespace FireStorm
Q_DECLARE_METATYPE(FireStorm::BatteryStatus)
