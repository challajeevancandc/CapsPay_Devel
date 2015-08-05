/**
 * Admin's setup - Deduction Limit detail viewmodel
 * 
 * @author kshahu
 * 
 */
Ext.define('CapsPay.view.adminview.setup.deductionlimits.DeductionLimitDetailModel', {
	extend : 'Ext.app.ViewModel',
	requires : [ 'CapsPay.model.setup.DeductionLimit',
			'CapsPay.model.common.DeductionClass' ],
	alias : 'viewmodel.setup-deductionlimitdetail-viewmodel',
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
		},
		/*for deduction class combo*/
		deductionClassList : {
			model : 'CapsPay.model.common.DeductionClass',
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'commonController/getDeductionClassList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	/* declaration end */
	}
});