/**
* view controller of system's W/c Mapping view
* @author svangara
*/

Ext.define('CapsPay.view.system.workstatus.WorkStatusDetailController', {
    extend: 'Ext.app.ViewController',
    mixins:['CapsPay.util.CommonToolbarFn'],
    alias: 'controller.workstatusviewctrl',
    onWorkStatusSelect:function(selModl,selectedRecord,eOpt){
    	if(selectedRecord[0]!=undefined)
    	this.lookupReference('workstatusform').loadRecord(selectedRecord[0]);
    }
});
