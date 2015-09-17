/**
 * Client - Client Truck Loading Date detail viewmodel.
 * 
 * @author kshahu 
 */

Ext.define('CapsPay.view.adminview.client.clienttruckloadingdates.ClientTruckLoadingDateModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.client-clienttruckloadingdate-viewmodel',
	requires : [ 'CapsPay.model.client.ClientTruckLoadingDate' ],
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
		yearComboList : {
			model : 'CapsPay.model.client.ClientTruckLoadingDate',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'clientTruckLoadingDateController/getYearComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	}

});