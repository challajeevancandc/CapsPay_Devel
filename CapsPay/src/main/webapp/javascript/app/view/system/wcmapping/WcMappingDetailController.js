/**
* view controller of system's W/c Mapping view
* @author svangara
*/

Ext.define('CapsPay.view.system.wcmapping.WcMappingDetailController', {
    extend: 'Ext.app.ViewController',
    mixins:['CapsPay.util.CommonToolbarFn'],
    alias: 'controller.wcmappingviewctrl',
    onWcMappingSelect:function(selModl,selectedRecord,eOpt){
    	if(selectedRecord[0]!=undefined)
    	this.lookupReference('wcmappingform').loadRecord(selectedRecord[0]);
    }
});
