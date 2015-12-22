/**
 * Pay type search viewmodel
 * 
 * @author kshahu
 * 
 */
Ext.define('CapsPay.view.mainview.batch.timecards.hourtimecard.PayTypeSearchWindowModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.timecard-paytypesearch-viewmodel',
	requires : ['CapsPay.model.batch.timecard.PayType'],
	stores : {
		// for pay type Search Combo
		payTypeComboList : {
			fields : [ 'payType', 'description' ],
			data : [ {
				"payType" : "pay_type",
				"description" : "Pay Type"
			}, {
				"payType" : "description",
				"description" : "Description"
			}]
		},
		payTypeSearchList : {
			model : 'CapsPay.model.batch.timecard.PayType',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'commonController/getPayTypeList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	/* declaration end */
	}
});