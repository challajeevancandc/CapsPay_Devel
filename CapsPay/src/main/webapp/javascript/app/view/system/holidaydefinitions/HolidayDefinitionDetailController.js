/**
* view controller of system's HolidayDefinition view
* @author svangara
*/

Ext.define('CapsPay.view.system.holidaydefinitions.HolidayDefinitionDetailController', {
    extend: 'Ext.app.ViewController',
    /*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
//    mixins:['CapsPay.util.CommonToolbarFn'],
    mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
    alias: 'controller.holidaydefinitionviewctrl'
//    onHolidayDefinitionSelect:function(view,selectedRecord,item,index,event){
//    	if(selectedRecord !=undefined){
//    		//Getting the form Object
//    		var holidayDefinitionForm=this.lookupReference('holidaydefinitionform');
//    		holidayDefinitionForm.loadRecord(selectedRecord);
//    		//calling this mixin function to enable the toolbar buttons like save/delete/duplicate
//    		this.enableButtonsOnRecordSelection(holidayDefinitionForm);
//    	}
//    }
});
