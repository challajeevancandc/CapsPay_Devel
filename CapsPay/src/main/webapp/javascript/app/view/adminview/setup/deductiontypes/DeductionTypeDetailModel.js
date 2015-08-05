/**
 * Admin's setup - DeductionType detail viewmodel
 * 
 * @author kshahu
 * 
 */
Ext.define('CapsPay.view.adminview.setup.deductiontypes.DeductionTypeDetailModel', {
	extend : 'Ext.app.ViewModel',
	requires : [ 'CapsPay.model.setup.DeductionType' ],
	alias : 'viewmodel.setup-deductiontypedetail-viewmodel',
	stores : {
		/* DeductionType store declaration */
		setupDeductionTypeList : {
			model : 'CapsPay.model.setup.DeductionType',
			autoLoad : true,
			autoDestroy : true,
			remoteSort : true,
			pageSize : Helper.getDefaultPageSize(),
			startIndex : 0,
			remoteFilter : false,
			sorters : [ {
				property : 'description',
				direction : 'asc'
			} ],
			proxy : {
				type : 'ajax',
				url : 'deductionTypeController/getDeductionTypeList',
				simpleSortMode : true,
				startParam : 'startIndex',
				limitParam : 'pageSize',
				sortParam : 'sortColumn',
				directionParam : 'sortDirection',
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
		/*for deduction class combo*/
		deductionClassList : {
			model : 'CapsPay.model.common.DeductionClass',
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'commonController/getDeductionClassList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		calculatedOnList : {
			model : 'CapsPay.model.setup.DeductionType',
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'deductionTypeController/getCalculatedOnList',
				actionMethods : {
					read : 'GET'
				},
				jsonData : true,
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		calculatedByList : {
			model : 'CapsPay.model.setup.DeductionType',
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'deductionTypeController/getCalculatedByList',
				actionMethods : {
					read : 'GET'
				},
				jsonData : true,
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
		//for Calculate On Combo list
		calcOnList:{
			fields: ['calcOnValue', 'calcOnDescription'],
		    data : [
		        {"calcOnValue":"G", "calcOnDescription":"Gross"},
		        {"calcOnValue":"TG", "calcOnDescription":"Taxable Gross"},
		        {"calcOnValue":"PG", "calcOnDescription":"Pensionable Gross"},
		        {"calcOnValue":"SG", "calcOnDescription":"Scale Gross"},
		        {"calcOnValue":"STG", "calcOnDescription":"Straight Time Gross"},
		        {"calcOnValue":"STH", "calcOnDescription":"Straight Time Hours"},
		        {"calcOnValue":"H", "calcOnDescription":"Hours"},
		        {"calcOnValue":"D", "calcOnDescription":"Day"},
		        {"calcOnValue":"F", "calcOnDescription":"Flat"}
		        //...
		    ]
		},
		//for Calculate By Combo list
		calcByList:{
			fields: ['calcByValue', 'calcByDescription'],
		    data : [
		        {"calcByValue":"F", "calcByDescription":"Flat rate calculation"},
		        {"calcByValue":"P", "calcByDescription":"Calculation based on the given rate"}
		        //...
		    ]
		}
	/* declaration end */
	}
});