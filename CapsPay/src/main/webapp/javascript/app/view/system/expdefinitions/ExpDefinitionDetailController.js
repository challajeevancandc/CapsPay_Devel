/**
* view controller of system's ExpDefinition view
* @author svangara
*/

Ext.define('CapsPay.view.system.expdefinitions.ExpDefinitionDetailController', {
    extend: 'Ext.app.ViewController',
    mixins:['CapsPay.util.CommonToolbarFn'],
    alias: 'controller.expdefinitionviewctrl',
    onExpDefinitionSelect:function(selModl,selectedRecord,eOpt){
    	if(selectedRecord[0]!=undefined)
    	this.lookupReference('expdefinitionform').loadRecord(selectedRecord[0]);
    }
});
