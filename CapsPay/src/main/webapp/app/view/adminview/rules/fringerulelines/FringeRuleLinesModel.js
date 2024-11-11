/**
 * Admin's rules - Fringe Rule Lines viewmodel
 * 
 * @author svangara
 * 
 */
Ext.define('CapsPay.view.adminview.rules.fringerulelines.FringeRuleLinesModel', {
	extend : 'Ext.app.ViewModel',
	requires : ['CapsPay.model.rules.FringeRuleLines','CapsPay.model.rules.FringeLineDetailWelfareDays'],
	alias : 'viewmodel.rules-fringerulelines-viewmodel',
	stores : {
		/* FringeRuleLines store declaration */
		fringeRuleLinesList : {
			model : 'CapsPay.model.rules.FringeRuleLines',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'fringeRuleLinesController/getFringeRuleLineList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},

		fringeLineEfectiveDateComboList : {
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
				url : 'fringeRuleLinesController/getOtRuleEffectiveDateList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		// Fringe Rule combo list
		fringeRuleList : {
			model : 'CapsPay.model.rules.FringeRule',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'fringeRuleController/getFringeRuleComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		// Fringe Type and sub type combo list
		fringeTypeList : {
			model : 'CapsPay.model.rules.FringeType',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'fringeTypeController/getFringeTypeComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		// for Time Rounding Code Combo list
		roundingCodeList : {
			fields : ['roundingCode', 'roundingCodeDesc'],
			data : [{
				"roundingCode" : "NONE",
				"roundingCodeDesc" : "None"
			}, {
				"roundingCode" : "06",
				"roundingCodeDesc" : "06 Mins"
			}, {
				"roundingCode" : "10",
				"roundingCodeDesc" : "10 Mins"
			}, {
				"roundingCode" : "15",
				"roundingCodeDesc" : "15 Mins"
			}
			// ...
			]
		},
		// for RV Multiplier Cap Combo list
		multiplierCodeList : {
			fields : ['multiplierCode', 'multiplierCodeDesc'],
			data : [{
				"multiplierCode" : "NONE",
				"multiplierCodeDesc" : "None"
			}, {
				"multiplierCode" : "GROSS",
				"multiplierCodeDesc" : "Total Gross"
			}, {
				"multiplierCode" : "GROSSPEN",
				"multiplierCodeDesc" : "Total Fringeable Gross"
			}, {
				"multiplierCode" : "GGROSS",
				"multiplierCodeDesc" : "Guaranteed Gross"
			}, {
				"multiplierCode" : "1/5GGROSS",
				"multiplierCodeDesc" : "1/5 of Weekly Guaranteed Gross"
			}, {
				"multiplierCode" : "HWG",
				"multiplierCodeDesc" : "Max. of Hours Worked or Guaranteed"
			}, {
				"multiplierCode" : "SCHWG",
				"multiplierCodeDesc" : "(Scale) on Max. of hours Worked or Guaranteed"
			}, {
				"multiplierCode" : "SCPTM",
				"multiplierCodeDesc" : "(Scale) x Pay Type Multipliers"
			}, {
				"multiplierCode" : "STNGHWG",
				"multiplierCodeDesc" : "Only Straight Time X Neg. Rate on Max. of hours Worked or Guaranteed"
			}, {
				"multiplierCode" : "1XNGHWG",
				"multiplierCodeDesc" : "1 X Neg. Rate on Max. of hours Worked or Guaranteed"
			}, {
				"multiplierCode" : "STSCHWG",
				"multiplierCodeDesc" : "Only Straight Time X Scale on Max. of hours Worked or Guaranteed"
			}, {
				"multiplierCode" : "1XSCHWG",
				"multiplierCodeDesc" : "1 X Scale on Max. of hours Worked or Guaranteed"
			}, {
				"multiplierCode" : "1XSC",
				"multiplierCodeDesc" : "1 X Scale"
			}, {
				"multiplierCode" : "DAY",
				"multiplierCodeDesc" : "Flat Daily amount"
			}, {
				"multiplierCode" : "WEEK",
				"multiplierCodeDesc" : "Flat Weekly amount"
			}, {
				"multiplierCode" : "TTGROSS",
				"multiplierCodeDesc" : "Total Taxable Gross"
			}
			// ...
			]
		},
		getFringeLineDetailWelfareDays : {
			model : 'CapsPay.model.rules.FringeLineDetailWelfareDays',
			autoLoad : false,
			//autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'fringeRuleLinesController/getFringeLineDetailWelfareDays',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	/* declaration end */
	}
});