/**
 * This class is the view model for the HolidayDefinition detail view of system section in admin app.
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.holidaydefinitions.HolidayDefinitionModel', {
    extend: 'Ext.app.ViewModel',
    alias: 'viewmodel.system-holidaydefinition-viewmodel',
    requires:['CapsPay.model.system.HolidayDefinition'],
	stores:{
		systemHolidayDefinition:{
			 model:'CapsPay.model.system.HolidayDefinition',
			 autoLoad: true,
			 proxy: {
		            type: 'ajax',
		            url:'holidayDefinitionController/getAllHolidayList',
		            reader: {
		                type: 'json',
		                rootProperty: 'd'
		            }
		        }
		},
		holidayGroupComboList : {
			fields : [ 'holidayGroup'],
			data : [ {"holidayGroup" : "1"},
			         {"holidayGroup" : "2"},
			         {"holidayGroup" : "3"}
			// ...
			]
		}
	}
   
});