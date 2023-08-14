/**
 * Project - ProjectBatchFee viewmodel.
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.project.projectbatchfee.ProjectBatchFeeModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.project-projectbatchfee-viewmodel',
	requires : ['CapsPay.model.project.ProjectBatchFee'],
	stores : {
		projectBatchFeeList : {
			model : 'CapsPay.model.project.ProjectBatchFee',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'projectBatchFeeController/getProjectBatchFeeList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		
		ProjectBatchFeeEfectiveDateComboList : {
			fields : [{
				name : 'id',
				type : 'int'
			}, {
				name : 'effectiveDate',
				type : 'string'
			}],
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'projectBatchFeeController/getProjectBatchEffectiveDateList',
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