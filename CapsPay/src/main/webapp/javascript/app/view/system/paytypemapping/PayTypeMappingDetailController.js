/**
* view controller of system's PayTypeMapping view
* @author svangara
*/

Ext.define('CapsPay.view.system.paytypemapping.PayTypeMappingDetailController', {
    extend: 'Ext.app.ViewController',
    mixins:['CapsPay.util.CommonToolbarFn'],
    alias: 'controller.paytypemappingviewctrl',
    onPayTypeMappingSelect:function(selModl,selectedRecord,eOpt){
    	if(selectedRecord[0]!=undefined)
    	this.lookupReference('paytypemappingform').loadRecord(selectedRecord[0]);
    }
});
