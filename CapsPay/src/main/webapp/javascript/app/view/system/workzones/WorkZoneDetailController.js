/**
* view controller of system's Work Zone view
* @author svangara
*/

Ext.define('CapsPay.view.system.workzones.WorkZoneDetailController', {
    extend: 'Ext.app.ViewController',
    mixins:['CapsPay.util.CommonToolbarFn'],
    alias: 'controller.workzoneviewctrl',
    onWorkZoneSelect:function(selModl,selectedRecord,eOpt){
    	if(selectedRecord[0]!=undefined)
    	this.lookupReference('workzoneform').loadRecord(selectedRecord[0]);
    }
});
