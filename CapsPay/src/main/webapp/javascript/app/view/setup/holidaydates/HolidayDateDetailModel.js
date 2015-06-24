/**
 * This class is the view model for the holiday date detail view  of the application.
 * @author kshahu
 * 
 */
Ext.define('CapsPay.view.setup.holidaydates.HolidayDateDetailModel', {
    extend: 'Ext.app.ViewModel',
    requires:['CapsPay.model.setup.HolidayDate'],
    alias: 'viewmodel.setupholidaydatedetailviewmodel',
	stores:{
		/*holiday date store declaration*/
		setupHolidayDatesList:{
			model:'CapsPay.model.setup.HolidayDate',
			 autoLoad: false,
			 autoDestroy:true,
			 proxy: {
		            type: 'ajax',
		            url:'holidayDateController/getHolidayDatesList',
		            reader: {
		                type: 'json',
		                rootProperty: 'd'
		            }
		        }
		},
		holidayList:{
			model:'CapsPay.model.setup.HolidayDate',
			autoLoad: true,
			autoDestroy:true,
			proxy: {
		            type: 'ajax',
		            url:'holidayDateController/getHolidayList',
		            reader: {
		                type: 'json',
		                rootProperty: ''
		            }
		        }
		},
		holidayYearsList : {
			model : 'CapsPay.model.setup.HolidayDate',
			autoLoad : true,
			autoDestroy:true,
			proxy : {
				type : 'ajax',
				url :'holidayDateController/getHolidayYearsList',// CapsPay.util.Helper.getServicePath()+'Employees.json',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
		/*declaration end*/
	}
});