/**
* view controller of system's Other Pay Definition view
* @author svangara
*/

Ext.define('CapsPay.view.system.otherpaydefinition.OtherPayDefDetailController', {
    extend: 'Ext.app.ViewController',
    mixins:['CapsPay.util.CommonToolbarFn'],
    alias: 'controller.otherpaydefviewctrl',
    onOtherPayDefSelect:function(selModl,selectedRecord,eOpt){
    	if(selectedRecord[0]!=undefined)
    	this.lookupReference('otherpaydefform').loadRecord(selectedRecord[0]);
    }
});
