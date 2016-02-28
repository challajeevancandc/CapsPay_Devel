/**
 * Batch - Batch deduction detail viewmodel
 * 
 * @author kshahu
 * 
 */
Ext.define('CapsPay.view.mainview.batch.batchdeductions.BatchDeductionModel', {
	extend : 'Ext.app.ViewModel',
	requires : [ 'CapsPay.model.setup.DeductionType',
			'CapsPay.model.batch.BatchDeduction' ],
	alias : 'viewmodel.batch-batchdeduction-viewmodel',
	stores : {
		/* Deduction Type store declaration */
		deductionTypeComboList : {
			model : 'CapsPay.model.setup.DeductionType',
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'batchDeductionController/getDeductionTypeComboList',
				extraParams : {
					isUnionDeduction : 0,
					isAllowForBatch : 1
				},
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		batchDeductionList : {
			model : 'CapsPay.model.batch.BatchDeduction',
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'batchDeductionController/getBatchDeductionList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		calculatedByList : {
			// model : 'CapsPay.model.ComboModel',
			fields : [ {
				name : 'calcByValue',
				name : 'calcByDescription'
			} ],
			autoLoad : true,
			autoDestroy : true,
			data : [ {
				calcByValue : 'P',
				calcByDescription : 'Percentage'
			}, {
				calcByValue : 'F',
				calcByDescription : 'Flat'
			} ]
		}
	/* declaration end */
	}
});