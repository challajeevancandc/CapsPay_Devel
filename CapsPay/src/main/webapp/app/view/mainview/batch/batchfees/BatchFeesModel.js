/**
 * Batch - BatchFees viewmodel.
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.batch.batchfees.BatchFeesModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.batch-batchfees-viewmodel',
	requires : [ 'CapsPay.model.batch.BatchFees'],
	stores : {
		batchFeeList : {
			model : 'CapsPay.model.batch.BatchFees',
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
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	}

});