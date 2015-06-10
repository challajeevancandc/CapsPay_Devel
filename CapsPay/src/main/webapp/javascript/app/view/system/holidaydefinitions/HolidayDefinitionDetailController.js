/**
* view controller of system's HolidayDefinition view
* @author svangara
*/

Ext.define('CapsPay.view.system.holidaydefinitions.HolidayDefinitionDetailController', {
    extend: 'Ext.app.ViewController',
    mixins:['CapsPay.util.CommonToolbarFn'],
    alias: 'controller.holidaydefinitionviewctrl',
    onHolidayDefinitionSelect:function(selModl,selectedRecord,eOpt){
    	if(selectedRecord[0]!=undefined)
    	this.lookupReference('holidaydefinitionform').loadRecord(selectedRecord[0]);
    }
});
