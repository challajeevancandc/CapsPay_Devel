/**
 * This class is the view model for the NonSymTaxLocation detail view of system
 * section in admin app.
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.nonsymmetrytax.NonSymmetryTaxModel',
{
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.system-nonsymmetrytax-viewmodel',
	requires : [ 'CapsPay.model.system.NonSymmetryTax','CapsPay.model.common.TaxType', 'CapsPay.model.system.NonSymmetryTaxClient'],
	stores : {
		systemNonSymmetryTaxList : {
			model : 'CapsPay.model.system.NonSymmetryTax',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'nonSymmetryTaxController/getNonSymmetryTaxList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		systemNonSymmetryTaxClientList : {
			model : 'CapsPay.model.system.NonSymmetryTaxClient',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'nonSymmetryTaxController/getNonSymmetryTaxClientListForTax',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		taxTypeCombolist : {
			model : 'CapsPay.model.common.TaxType',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'taxTypeController/getTaxTypeComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		employeeTypelist : {
			model : 'CapsPay.model.common.EmployeeType',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'commonController/getEmployeeTypeComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		workersCompensationCombolist : {
			model : 'CapsPay.model.system.WcType',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'wcTypeController/getWcTypeComboListByContractType',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		// for Calc By Combo list
		calcByList : {
			fields : [ 'calcByValue', 'calcByDescription' ],
			data : [ {
				"calcByValue" : "P",
				"calcByDescription" : "Percentage"
			}, {
				"calcByValue" : "F",
				"calcByDescription" : "Flat"
			}, {
				"calcByValue" : "H",
				"calcByDescription" : "Hour"
			}
			// ...
			]
		},

		// for Calc On Combo list
		calcOnList : {
			fields : [ 'calcOnValue', 'calcOnDescription' ],
			data : [ {
				"calcOnValue" : "A",
				"calcOnDescription" : "All Locations"
			}, {
				"calcOnValue" : "RS",
				"calcOnDescription" : "Resident State"
			}, {
				"calcOnValue" : "RL",
				"calcOnDescription" : "Resident Locality"
			}, {
				"calcOnValue" : "RC",
				"calcOnDescription" : "Resident City"
			}, {
				"calcOnValue" : "RO",
				"calcOnDescription" : "Resident County"
			}, {
				"calcOnValue" : "NS",
				"calcOnDescription" : "Non Resident State"
			}, {
				"calcOnValue" : "NL",
				"calcOnDescription" : "Non Resident Locality"
			}, {
				"calcOnValue" : "NC",
				"calcOnDescription" : "Non Resident City"
			}, {
				"calcOnValue" : "NO",
				"calcOnDescription" : "Non Resident County"
			}
			// ...
			]
		}
	}

});