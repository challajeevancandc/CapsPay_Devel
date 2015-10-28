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
		projectBatchFeesList : {
			model : 'CapsPay.model.batch.BatchFees',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : '',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		feeTypeList : {
			model : 'CapsPay.model.project.ProjectBatchFees',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : '',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	}

});