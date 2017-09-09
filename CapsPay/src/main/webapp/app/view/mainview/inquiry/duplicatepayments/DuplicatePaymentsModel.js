/**
 * This class is the view model for the DuplicatePayments view of inquiry section in main app.
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.inquiry.duplicatepayments.DuplicatePaymentsModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.inquiry-duplicatepayments-viewmodel',
	requires : ['CapsPay.model.inquiry.DuplicatePayments'],
	stores : {
		duplicatePaymentsList : {
			model : 'CapsPay.model.inquiry.DuplicatePayments',
			autoLoad : false,
			autoDestroy : true,
			remoteSort : true,
			pageSize : 100,
			startIndex : 0,
			remoteFilter : true,
			proxy : {
				type : 'ajax',
				url : 'submitReportController/getDuplicatePaymentList',
				timeout : 1500000,
				simpleSortMode : true,
				startParam : 'startIndex',
				limitParam : 'pageSize',
				sortParam : 'sortColumn',
				directionParam : 'sortOrder',
				actionMethods : {
					read : 'GET'
				},
				jsonData : true,
				reader : {
					type : 'json',
					rootProperty : 'data',
					totalProperty : 'total'
				}
			}
		}
	}
});