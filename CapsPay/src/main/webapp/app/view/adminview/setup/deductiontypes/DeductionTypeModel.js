/**
 * Admin's setup - DeductionType detail viewmodel
 * 
 * @author kshahu
 * 
 */
Ext.define('CapsPay.view.adminview.setup.deductiontypes.DeductionTypeModel', {
	extend : 'Ext.app.ViewModel',
	requires : ['CapsPay.model.setup.DeductionType'],
	alias : 'viewmodel.setup-deductiontype-viewmodel',
	stores : {
		/* DeductionType store declaration */
		setupDeductionTypeList : {
			model : 'CapsPay.model.setup.DeductionType',
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'deductionTypeController/getDeductionTypeList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		/* for deduction class combo */
		deductionClassList : {
			model : 'CapsPay.model.common.DeductionClass',
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'commonController/getDeductionClassComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		revenueGlAccountList : {
			model : 'CapsPay.model.eor.GLAccount',
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'glAccountController/getGLAccountComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		revenueGlDebitAccountList : {
			model : 'CapsPay.model.eor.GLAccount',
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'glAccountController/getGLAccountComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		revenueGlCreditAccountList : {
			model : 'CapsPay.model.eor.GLAccount',
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'glAccountController/getGLAccountComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		// for Calculate On Combo list
		calculateOnList : {
			fields : ['calculateOnValue', 'calculateOnDescription'],
			data : [{
				"calculateOnValue" : "G",
				"calculateOnDescription" : "Gross"
			}, {
				"calculateOnValue" : "TG",
				"calculateOnDescription" : "Taxable Gross"
			}, {
				"calculateOnValue" : "PG",
				"calculateOnDescription" : "Pensionable Gross"
			}, {
				"calculateOnValue" : "SG",
				"calculateOnDescription" : "Scale Gross"
			}, {
				"calculateOnValue" : "STG",
				"calculateOnDescription" : "Straight Time Gross"
			}, {
				"calculateOnValue" : "STH",
				"calculateOnDescription" : "Straight Time Hours"
			}, {
				"calculateOnValue" : "H",
				"calculateOnDescription" : "Hours"
			}, {
				"calculateOnValue" : "D",
				"calculateOnDescription" : "Day"
			}, {
				"calculateOnValue" : "F",
				"calculateOnDescription" : "Flat"
			}
			// ...
			]
		},
		// for Calculate By Combo list
		calculateByList : {
			fields : ['calculateByValue', 'calculateByDescription'],
			data : [{
				"calculateByValue" : "F",
				"calculateByDescription" : "Flat rate calculation"
			}, {
				"calculateByValue" : "P",
				"calculateByDescription" : "calculation based on the given rate"
			}
			// ...
			]
		},
		prDeductionTypeComboList : {
			fields : [{
				name : 'w2CodeId',
				type : 'int'
			}, {
				name : 'description',
				type : 'string'
			}, {
				name : 'w2Code',
				type : 'string'
			}],
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'deductionController/getW2CodeTypeDtoList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	/* declaration end */
	} 
});