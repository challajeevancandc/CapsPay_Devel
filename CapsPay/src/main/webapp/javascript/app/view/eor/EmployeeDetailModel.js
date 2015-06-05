/**
 * This class is the view model for the Employee detail view of the application.
 */
Ext.define('CapsPay.view.eor.EmployeeDetailModel', {
    extend: 'Ext.app.ViewModel',

    alias: 'viewmodel.employeeviewmodel',
    requires:['CapsPay.model.EORData'],
    data: {
        //name: 'CapsPay'
    },
	stores:{
		EorEmployees:{
			 model:'CapsPay.model.EORData',
			 autoLoad: true,
			 proxy: {
		            type: 'ajax',
		            url:CapsPay.util.Helper.getServicePath()+'Employees.json',
		            reader: {
		                type: 'json',
		                rootProperty: 'employees'
		            }
		        }
		}
	}
   
});