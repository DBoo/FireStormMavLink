# FireStormGCS
Exercise For Firestorm 
<h2>Requirements</h2>
<ul>
  <li>Ubuntu 24.10 LTS, this is necesary for getting px4 simulator to build and run.</li>
  <li>MAVSDK <https://github.com/mavlink/MAVSDK></li>
  <li> Qt 6.9.x (I used 6.9.3)</li>
  <li> PX4 Simulator - https://docs.px4.io/main/en/simulation </li>
</ul>
<h2>Notes</h2>
    <ul>
    <li>After building and installing px4 simulator,  run it from its install directory with: <b>make px4_sitl gz_x500_baylands</b> </li>
    <li>There were issues when trying to connect remotely to simulator.</li>
    <li> The PX4 button at the top of my app when pressed will  open a dialog for you to tell it where the px4 is running.  Just hit the <b>Accept</b> button and do not worry about ip address or port.  This software is hardcoded to talk to px4 simulator running locally</li>
    <li> Youy can run doxygen from the root directory to generate code documenation.</li>
    </ul>
      <h2> How to build and run</h2>
      <ul>
        <li>Make sure MAVSDK is installed. I installed it with <i>make install</i> as sudo.  This installed it in "/usr/local" from which my cmake file for this project could find it.</li>
        <li>Build with Qt Creator</li>
        <li> Start px4 simulator with <i>make px4_sitl gz_x500_baylands</i>.</li>
        <li> Run application from QtCreator (run button) then, with UI up, click on the PX4 icon in the upper right of the application's window.  From here just hit the <b>Accept</b> button in the px4 settings dialog. Do not bother to fill in any info for the ip adress or port as they are not used.</li>
        <li> Results - If connected the title bar at the top of the UI should go from red to green and display "Connected" at the top left of the application's window.</li>
        <li> "You should see battery status update once connected. and the take off and land button should work.  The map should also move to where the simulation is running.</li>
        <li> YOu can pan and zoom with mouse or if you have a touch screen you can pinch to zoom in/out <i><(Note map assumes you have network connection to download tiles)</i></li>
        <li> The center button at the bottom of screen will center map on  vehicles location (px4), but you can't really scroll away from vehicles psotion as next update will recenter map (bug) </li>
        <li> You can set the theme to dark or light in the Main.qml (probable not complete though)</li>
      </ul>
<img width="2033" height="1136" alt="Screenshot from 2025-10-27 11-59-05" src="https://github.com/DBoo/FireStormGCS/blob/main/fireStormGroundControlDemo.png" />
