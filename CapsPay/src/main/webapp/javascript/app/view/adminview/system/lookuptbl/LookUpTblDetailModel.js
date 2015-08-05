/**
 * This class is the view model for the system's lookup table detail view of the application.
 */
Ext.define('CapsPay.view.adminview.system.lookuptbl.LookUpTblDetailModel', {
    extend: 'Ext.app.ViewModel',
    alias: 'viewmodel.system-lookuptbl-viewmodel',
    requires:['CapsPay.model.system.LookUpTable'],
	stores:{
		systemLookUpTbls:{
			 model:'CapsPay.model.system.LookUpTable',
			 autoLoad: true,
			 proxy: {
		            type: 'ajax',
		            url:'lookupController/getAllLookupValues',//CapsPay.util.Helper.getServicePath()+'Employees.json',
		            reader: {
		                type: 'json',
		                rootProperty: 'd'
		            }
		        }
		}
	}
   
});