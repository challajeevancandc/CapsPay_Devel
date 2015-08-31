/**
 * This class is the view model for the set up contract-union-deduction detail view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.contractuniondeductions.ContractUnionDeductionDetailModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.setup-contractuniondeduction-viewmodel',
	requires : [ 'CapsPay.model.setup.ContractUnionDeduction' ],
	stores : {
		setupContractUnionDeductions : {
			model : 'CapsPay.model.setup.ContractUnionDeduction',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url :'contractUnionDeductionController/getContractUnionDeductionsList',// CapsPay.util.Helper.getServicePath()+'Employees.json',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		setupContractUnionLocals : {
			model : 'CapsPay.model.setup.ContractUnionDeduction',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url :'contractUnionDeductionController/getContractUnionLocalList',// CapsPay.util.Helper.getServicePath()+'Employees.json',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		
		//for Calculate By Combo list
		calculateByList:{
			fields: ['calculateByValue', 'calculateByDescription'],
		    data : [
		        {"calculateByValue":"P", "calculateByDescription":"Percentage"},
		        {"calculateByValue":"F", "calculateByDescription":"Flat"}
//		        {"calculateByValue":"H", "calculateByDescription":"Hour"}
		        //...
		    ]
		},
		//for Calculate On Combo list
		calculateOnList:{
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
		DeductionPayList:{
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