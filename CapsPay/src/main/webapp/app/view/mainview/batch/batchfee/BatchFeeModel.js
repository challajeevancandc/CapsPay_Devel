/**
 * Batch - BatchFee viewmodel.
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.batch.batchfee.BatchFeeModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.batch-batchfee-viewmodel',
	requires : [ 'CapsPay.model.batch.BatchFee'],
	stores : {
		batchFeeList : {
			model : 'CapsPay.model.batch.BatchFee',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'batchFeeController/getBatchFeeList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		feeTypeComboList : {
			model : 'CapsPay.model.setup.FeeType',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'feeTypeController/getFeeTypeComboList',
				extraParams : {
					isBatchFee : '1'
				},
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	}

});