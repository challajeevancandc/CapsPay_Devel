/**
 * This class is the view model for the HolidayDefinition detail view of system section in admin app.
 * @author svangara
 */

Ext.define('CapsPay.view.system.holidaydefinitions.HolidayDefinitionDetailModel', {
    extend: 'Ext.app.ViewModel',
    alias: 'viewmodel.holidaydefinitionviewmodel',
    requires:['CapsPay.model.system.HolidayDefinition'],
	stores:{
		systemHolidayDefinition:{
			 model:'CapsPay.model.system.HolidayDefinition',
			 autoLoad: true,
			 proxy: {
		            type: 'ajax',
		            url:'holidayDefinitionController/getAllHolidayList',//CapsPay.util.Helper.getServicePath()+'Employees.json',
		            reader: {
		                type: 'json',
		                rootProperty: 'd'
		            }
		        }
		}
	}
   
});