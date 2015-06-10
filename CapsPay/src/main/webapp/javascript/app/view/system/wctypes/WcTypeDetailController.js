/**
* view controller of system's W/c Type view
* @author svangara
*/

Ext.define('CapsPay.view.system.wctypes.WcTypeDetailController', {
    extend: 'Ext.app.ViewController',
    mixins:['CapsPay.util.CommonToolbarFn'],
    alias: 'controller.wctypeviewctrl',
    onWcTypeSelect:function(selModl,selectedRecord,eOpt){
    	if(selectedRecord[0]!=undefined)
    	this.lookupReference('wctypeform').loadRecord(selectedRecord[0]);
    }
});
