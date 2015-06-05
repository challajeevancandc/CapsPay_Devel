/**
* view controller of system's location view
*/

Ext.define('CapsPay.view.system.location.LocationDetailController', {
    extend: 'Ext.app.ViewController',
    mixins:['CapsPay.util.CommonToolbarFn'],
    alias: 'controller.locationviewctrl',
    onLocationSelect:function(selModl,selectedRecord,eOpt){
    	if(selectedRecord[0]!=undefined)
    	this.lookupReference('locationform').loadRecord(selectedRecord[0]);
    }
});
