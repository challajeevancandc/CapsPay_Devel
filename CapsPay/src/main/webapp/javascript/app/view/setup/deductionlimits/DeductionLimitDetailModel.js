/**
 * Admin's setup - Deduction Limit detail viewmodel
 * 
 * @author kshahu
 * 
 */
Ext.define('CapsPay.view.setup.deductionlimits.DeductionLimitDetailModel', {
	extend : 'Ext.app.ViewModel',
	requires : [ 'CapsPay.model.setup.DeductionLimit' ],
	alias : 'viewmodel.setupdeductionlimitdetailviewmodel',
	stores : {
		/* Deduction Limit store declaration */
		setupDeductionLimitList : {
			model : 'CapsPay.model.setup.DeductionLimit',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'deductionLimitController/getDeductionLimitList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	/* declaration end */
	}
});