/**
 * This class is the view model for the holiday date detail view  of the application.
 * @author kshahu
 * 
 */
Ext.define('CapsPay.view.adminview.setup.holidaydates.HolidayDateDetailModel', {
	extend : 'Ext.app.ViewModel',
	requires : [ 'CapsPay.model.setup.HolidayDate' ],
	alias : 'viewmodel.setup-holidaydatedetail-viewmodel',
	stores : {
		/*holiday date store declaration*/
		setupHolidayDatesList : {
			model : 'CapsPay.model.setup.HolidayDate',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'holidayDateController/getHolidayDatesList',
				reader : {
					type : 'json',
					rootProperty : 'd'
				}
			}
		},
		//for Year Combo list
		holidayYearsList:{
			fields: ['year', 'description'],
		    data : [
		        {"year":"2013", "description":""},
		        {"year":"2014", "description":""},
		        {"year":"2015", "description":""},
		        {"year":"2016", "description":""},
		        {"year":"2017", "description":""},
		        {"year":"2018", "description":""},
		        {"year":"2019", "description":""},
		        {"year":"2020", "description":""},
		        {"year":"2021", "description":""},
		        {"year":"2022", "description":""},
		        {"year":"2023", "description":""}
		        //...
		    ]
		}
	/*declaration end*/
	}
});