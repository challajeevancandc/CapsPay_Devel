/**
 * Client - Client Truck Loading Date detail viewmodel.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clienttruckloadingdates.ClientTruckLoadingDateModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.client-clienttruckloadingdate-viewmodel',
	requires : ['CapsPay.model.client.ClientTruckLoadingDate'],
	stores : {
		clientTruckLoadingDateList : {
			model : 'CapsPay.model.client.ClientTruckLoadingDate',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'clientTruckLoadingDateController/getClientTruckLoadingDateList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		// for year Combo List
		truckLoadingYearComboList : {
			fields : ['year'],
			data : [{
				"year" : "2011"
			}, {
				"year" : "2012"
			}, {
				"year" : "2013"
			}, {
				"year" : "2014"
			}, {
				"year" : "2015"
			}, {
				"year" : "2016"
			}, {
				"year" : "2017"
			}, {
				"year" : "2018"
			}, {
				"year" : "2019"
			}, {
				"year" : "2020"
			}, {
				"year" : "2021"
			}, {
				"year" : "2022"
			}, {
				"year" : "2023"
			}, {
				"year" : "2024"
			}, {
				"year" : "2025"
			}, {
                "year" : "2026"
            }]
		}

	// yearComboList : {
	// model : 'CapsPay.model.client.ClientTruckLoadingDate',
	// autoLoad : false,
	// autoDestroy : true,
	// proxy : {
	// type : 'ajax',
	// url : 'clientTruckLoadingDateController/getYearComboList',
	// reader : {
	// type : 'json',
	// rootProperty : ''
	// }
	// }
	// }
	}

});