#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QThread>

#include <source/controller.h>
#include <source/imageprovider.h>
#include "mavlinkbridge.h"


// #include <mavsdk/plugins/mavlink_passthrough/mavlink_passthrough.h>
// #include <plugins/telemetry/telemetry.h>
int main(int argc, char *argv[])
{
    // Initialize MAVSDK with GroundStation component type
    mavsdk::Mavsdk mavsdk{mavsdk::Mavsdk::Configuration{mavsdk::ComponentType::GroundStation}};

    QGuiApplication app(argc, argv);
    QGuiApplication::setApplicationDisplayName("FSGC");
    QCoreApplication::setOrganizationName("boosalis");
    QCoreApplication::setApplicationVersion("1.0");

    QQmlApplicationEngine engine;
    QQmlContext* context = engine.rootContext();

    //* Important Dimensions resource set in cmake to use a table or a phone device
    qmlRegisterSingletonType( QUrl("qrc:/Dimensions.qml"), "com.firestorm.dimensions", 1, 0, "Dimensions" );
    qmlRegisterType<FireStorm::Controller>("Controller", 1, 0, "Controller");

    engine.addImportPath("qrc:/qml");
    FireStorm::Controller *controller = new FireStorm::Controller();
    controller->init();
    context->setContextProperty("controller",controller);

    // Add custom image provider for dynamic battery icons
    FireStorm::ImageProvider *batteryImageProvider = new FireStorm::ImageProvider();
    engine.addImageProvider(QLatin1String("batteryIcons"),batteryImageProvider);
    context->setContextProperty("batteryImageProvider",batteryImageProvider);

    /*!< This thread for backend which communicates with px4 device */
    QThread* mavlinkThread = new QThread(nullptr);
    FireStorm::MavLinkBridge *mavlinkBridge = new FireStorm::MavLinkBridge();
    mavlinkBridge->moveToThread(mavlinkThread);
    mavlinkThread->start();

    QObject::connect(mavlinkThread,&QThread::started,
                     mavlinkBridge,&FireStorm::MavLinkBridge::initSlot);
    QObject::connect(
        mavlinkThread,
        &QThread::started,
        &app,
        [&]() {
            /*!< These connections go across threds from controller -> mavlinkbridge */
            QObject::connect(controller,&FireStorm::Controller::backendConnectToPX4,
                             mavlinkBridge,&FireStorm::MavLinkBridge::connectToPx4Slot);
            QObject::connect(controller,&FireStorm::Controller::tellPX4ToTakeOff,
                             mavlinkBridge,&FireStorm::MavLinkBridge::tellPX4ToTakeOffSlot);
            QObject::connect(controller,&FireStorm::Controller::tellPX4ToLand,
                             mavlinkBridge,&FireStorm::MavLinkBridge::tellPX4ToLandSlot);

            /*!< These connections go across threds from mavlinkbridge -> controller */
            QObject::connect(mavlinkBridge,&FireStorm::MavLinkBridge::connectToVehicleStatus,
                             controller,&FireStorm::Controller::connectToVehicleStatusSlot);
            QObject::connect(mavlinkBridge,&FireStorm::MavLinkBridge::updateBatteryStatus,
                             controller,&FireStorm::Controller::updateBatteryStatusSlot);
            QObject::connect(mavlinkBridge,&FireStorm::MavLinkBridge::updateVehicleTelemetry,
                             controller,&FireStorm::Controller::updateVehicleTelemetrySlot);
        });

    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreationFailed,
        &app,
        []() { QCoreApplication::exit(-1); },
        Qt::QueuedConnection);
    engine.load(QUrl(QStringLiteral("qrc:/qml/Main.qml")));

    return app.exec();
}
