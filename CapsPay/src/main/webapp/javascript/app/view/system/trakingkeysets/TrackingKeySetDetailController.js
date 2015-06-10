/**
* view controller of system's trakingkeyset view
* @author svangara
*/

Ext.define('CapsPay.view.system.trakingkeysets.TrackingKeySetDetailController', {
    extend: 'Ext.app.ViewController',
    mixins:['CapsPay.util.CommonToolbarFn'],
    alias: 'controller.trakingkeysetviewctrl',
    onTrakingKeySetSelect:function(selModl,selectedRecord,eOpt){
    	if(selectedRecord[0]!=undefined)
    	this.lookupReference('trakingkeysetform').loadRecord(selectedRecord[0]);
    }
});
