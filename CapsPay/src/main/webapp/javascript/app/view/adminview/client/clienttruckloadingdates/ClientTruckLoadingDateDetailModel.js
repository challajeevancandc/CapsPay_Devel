/**
 * Client - Client Truck Loading Date detail viewmodel.
 * 
 * @author kshahu 
 */

Ext.define('CapsPay.view.adminview.client.clienttruckloadingdates.ClientTruckLoadingDateDetailModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.client-clienttruckloadingdatedetail-viewmodel',
	requires : [ 'CapsPay.model.client.ClientTruckLoadingDate' ],
	stores : {
		clientTruckLoadingDateList : {
			model : 'CapsPay.model.client.ClientTruckLoadingDate',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'clientTruckLoadingDateController/getTruckLoadingDateList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		yearList : {
			model : 'CapsPay.model.client.ClientTruckLoadingDate',
			autoLoad : true,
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