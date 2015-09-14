/**
 * This class is the view model for the set up contract-union-deduction detail view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.contractuniondeductions.ContractUnionDeductionModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.setup-contractuniondeduction-viewmodel',
	requires : [ 'CapsPay.model.setup.ContractUnionDeduction' ],
	stores : {
		contractUnionDeductionList : {
			model : 'CapsPay.model.setup.ContractUnionDeduction',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url :'contractUnionDeductionController/getContractUnionDeductionsList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		contractUnionLocalComboList : {
			model : 'CapsPay.model.setup.ContractUnionDeduction',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url :'contractUnionDeductionController/getContractUnionLocalComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		deductionTypeComboList : {
			model : 'CapsPay.model.setup.ContractUnionDeduction',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url :'contractUnionDeductionController/getDeductionTypeComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		
		//for Calculate By Combo list
		calculateByCmoboList : {
			fields: ['calculateByValue', 'calculateByDescription'],
		    data : [
		        {"calculateByValue":"P", "calculateByDescription":"Percentage"},
		        {"calculateByValue":"F", "calculateByDescription":"Flat"}
//		        {"calculateByValue":"H", "calculateByDescription":"Hour"}
		        //...
		    ]
		},
		//for Calculate On Combo list
		calculateOnComboList : {
			fields: ['calculateOnValue', 'calculateOnDescription'],
		    data : [
		        {"calculateOnValue":"G", "calculateOnDescription":"Gross"},
		        {"calculateOnValue":"TG", "calculateOnDescription":"Taxable Gross"},
		        {"calculateOnValue":"PG", "calculateOnDescription":"Pensionable Gross"},
		        {"calculateOnValue":"SG", "calculateOnDescription":"Scale Gross"},
		        {"calculateOnValue":"STG", "calculateOnDescription":"Straight Time Gross"},
		        {"calculateOnValue":"STH", "calculateOnDescription":"Straight Time Hours"},
		        {"calculateOnValue":"H", "calculateOnDescription":"Hours"},
		        {"calculateOnValue":"D", "calculateOnDescription":"Day"},
		        {"calculateOnValue":"F", "calculateOnDescription":"Flat"}
		        //...
		    ]
		},
		
		//for Deduction Pay (When to Deduct)Combo list
		deductionPayComboList:{
			fields: ['deductPayValue', 'deductPayDescription'],
		    data : [
		        {"deductPayValue":"PC", "deductPayDescription":"Per Pay Check"},
		        {"deductPayValue":"AP", "deductPayDescription":"Per Work Period"}
//		        {"calculateByValue":"H", "calculateByDescription":"Hour"}
		        //...
		    ]
		}
		
	}

});