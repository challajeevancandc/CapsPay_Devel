/**
 * Eor - Void / Adjustments viewmodel.
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.voidadjustments.VoidAdjustmentsModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.eor-voidadjustments-viewmodel',
	requires : [ 'CapsPay.model.ComboModel'],
	stores : {
		voidAdjustmentsList : {
			model : 'CapsPay.model.ComboModel',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : '',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		
		// For Adjustment Combo List
		adjustmentTypeComboList : {
			fields : [ 'idAdjustment', 'valueAdjustment' ],
			data : [ {
				"idAdjustment" : "CUSTOMER_VOID",
				"valueAdjustment" : "Create customer void - No Adustment"
			}, {
				"idAdjustment" : "CREDIT_DEBIT",
				"valueAdjustment" : "Create Customer Credit/Debit Adjustment"
			}, {
				"idAdjustment" : "REISSUE_CHECK",
				"valueAdjustment" : "Create Void-Reissue Check Adjustment - just voids the check(s) and creates replacements"
			}, {
				"idAdjustment" : "WRONG_EMPLOYEE",
				"valueAdjustment" : "Paid wrong eor-employee - Credit/Debit Adjustment to other eor-employee"
			}, {
				"idAdjustment" : "WAGE_MOVE",
				"valueAdjustment" : "Wage Move/Merge employee records - No Adjustment - move all pay from one eor-employee to another"
			}, 
			// ...
			]
		},
		// for Employee Search Combo
		empSearchComboList : {
			fields : [ 'empSearch', 'empSearchParam' ],
			data : [ {
				"empSearch" : "idEmployee",
				"empSearchParam" : "Employee#"
			}, {
				"empSearch" : "SSN",
				"empSearchParam" : "SSN#"
			}, {
				"empSearch" : "SSN4LastName",
				"empSearchParam" : "Last 4 of SSN# + Last Name"
			}, {
				"empSearch" : "Names",
				"empSearchParam" : "Last Name, First Name"
			}, {
				"empSearch" : "Phone",
				"empSearchParam" : "Phone"
			}, {
				"empSearch" : "Corp",
				"empSearchParam" : "Corporation name"
			}, {
				"empSearch" : "CorpFedId",
				"empSearchParam" : "Corporation Federal ID"
			}
			// ...
			]
		}

	}

});