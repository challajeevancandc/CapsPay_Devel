/**
 * Client - Truck Loading Date detail viewmodel.
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.client.truckloadingdates.TruckLoadingDateModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.client-truckloadingdate-viewmodel',
	requires : [ 'CapsPay.model.client.TruckLoadingDate' ],
	stores : {
		truckLoadingDateList : {
			model : 'CapsPay.model.client.TruckLoadingDate',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : '',//'TruckLoadingDateController/getTruckLoadingDateList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		yearList : {
			model : 'CapsPay.model.client.TruckLoadingDate',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'TruckLoadingDateController/getYearComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	}

});