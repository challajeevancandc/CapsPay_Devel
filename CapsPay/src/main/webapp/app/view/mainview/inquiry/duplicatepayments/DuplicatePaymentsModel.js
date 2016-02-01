/**
 * This class is the view model for the DuplicatePayments view of inquiry section in main app.
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.inquiry.duplicatepayments.DuplicatePaymentsModel', {
    extend: 'Ext.app.ViewModel',
    alias: 'viewmodel.inquiry-duplicatepayments-viewmodel',
    requires:['CapsPay.model.inquiry.DuplicatePayments'],
	stores:{
		duplicatePaymentsList:{
			model : 'CapsPay.model.inquiry.DuplicatePayments',
			autoLoad : false,
			autoDestroy : true,
			remoteSort : false,
			pageSize : 100,//Helper.getDefaultPageSize(),
			startIndex : 0,
			remoteFilter : true,
			proxy : {
				type : 'ajax',
				url : 'duplicatePaymentController/getDuplicatePaymentList',
				simpleSortMode : true,
				startParam : 'startIndex',
				limitParam : 'pageSize',
				sortParam : 'sortColumn',
				directionParam : 'sortDirection',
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