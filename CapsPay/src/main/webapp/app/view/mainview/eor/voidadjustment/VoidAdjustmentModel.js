/**
 * Eor - Void / Adjustments viewmodel.
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.voidadjustment.VoidAdjustmentModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.eor-voidadjustment-viewmodel',
	requires : ['CapsPay.model.eor.VoidAdjustment'],
	stores : {
		voidAdjustmentList : {
			model : 'CapsPay.model.eor.VoidAdjustment',
			autoLoad : false,
			autoDestroy : true,
			pageSize : 100,
			startIndex : 0,
			remoteFilter : false,
			proxy : {
				type : 'ajax',
				url : 'voidAdjustmentController/getVoidAdjustmentList',
				simpleSortMode : true,
				startParam : 'startIndex',
				limitParam : 'pageSize',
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
		},
		projectList : {
			model : 'CapsPay.model.eor.VoidAdjustment',
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'projectController/getProjectHeaderComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		bankAccountList : {
			model : 'CapsPay.model.eor.VoidAdjustment',
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'bankAccountController/getBankAccountComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},

		// For Adjustment Combo List
		adjustmentTypeComboList : {
			fields : ['adjustmentId', 'valueAdjustment'],
			data : [{
				"adjustmentId" : "CUSTOMER_VOID",
				"valueAdjustment" : "Create Customer Void - No Adjustment"
			}, {
				"adjustmentId" : "CREDIT_DEBIT",
				"valueAdjustment" : "Create Customer Credit/Debit Adjustment"
			}, {
				"adjustmentId" : "CUSTOM_CREDIT_DEBIT",
				"valueAdjustment" : "Custom Credit/Debit Adjustment"
			}, {
				"adjustmentId" : "REISSUE_CHECK",
				"valueAdjustment" : "Create Void-Reissue Check Adjustment - just voids the check(s) and creates replacements"
			}, {
				"adjustmentId" : "REISSUE_CHECK_PRIOR_YEAR",
				"valueAdjustment" : "Create Void-Reissue Check Adjustment For Prior Year- just voids the check(s) and creates replacements"
			}, {
				"adjustmentId" : "WRONG_EMPLOYEE",
				"valueAdjustment" : "Paid wrong eor-employee - Credit/Debit Adjustment to other eor-employee"
			}, {
				"adjustmentId" : "WAGE_MOVE",
				"valueAdjustment" : "Wage Move/Merge employee records - No Adjustment - move all pay from one eor-employee to another"
			}]
		},
		
		// For Adjustment Reason Combo List
		adjustmentReasonComboList : {
			fields : ['adjustmentReasonId', 'valueAdjustmentReason'],
			data : [{
				"adjustmentReasonId" : "CLIENT_ERROR",
				"valueAdjustmentReason" : "Client Error"
			}, {
				"adjustmentReasonId" : "CAPS_ERROR",
				"valueAdjustmentReason" : "CAPS Error"
			}, {
				"adjustmentReasonId" : "RETRO",
				"valueAdjustmentReason" : "Retro"
			}, {
				"adjustmentReasonId" : "OTHER",
				"valueAdjustmentReason" : "Other"
			}]
		},

		// for Employee Search Combo
		eorEmployeeSearchComboList : {
			fields : ['searchType', 'searchBy'],
			data : [{
				"searchType" : "SSN",
				"searchBy" : "SSN#"
			}, {
				"searchType" : "SSN4LastName",
				"searchBy" : "Last 4 of SSN# + Last Name"
			}, {
				"searchType" : "Names",
				"searchBy" : "Last Name, First Name"
			}, {
				"searchType" : "Phone",
				"searchBy" : "Phone"
			}, {
				"searchType" : "Corp",
				"searchBy" : "Corporation name"
			}, {
				"searchType" : "CorpFedId",
				"searchBy" : "Corporation Federal ID"
			}]
		},

		adjustmentBatchList : {
			model : 'CapsPay.model.eor.VoidAdjustment',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'voidAdjustmentController/getAdjustmentBatchList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	}
});