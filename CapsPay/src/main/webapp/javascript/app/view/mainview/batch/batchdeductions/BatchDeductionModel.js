/**
 * Batch - Batch deduction detail viewmodel
 * 
 * @author kshahu
 * 
 */
Ext.define('CapsPay.view.mainview.batch.batchdeductions.BatchDeductionModel', {
	extend : 'Ext.app.ViewModel',
	requires : [ 'CapsPay.model.setup.DeductionType','CapsPay.model.batch.BatchDeduction' ],
	alias : 'viewmodel.batch-batchdeduction-viewmodel',
	stores : {
		/* Deduction Type store declaration */
		deductionTypeList : {
			model : 'CapsPay.model.setup.DeductionType',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'batchDeductionController/getDeductionTypeList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		batchDeductionList : {
			model : 'CapsPay.model.batch.BatchDeduction',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'batchDeductionController/getBatchDeductionListList',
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