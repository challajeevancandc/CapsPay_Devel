/**
 * Admin's setup - FeeType detail viewmodel
 * 
 * @author kshahu
 * 
 */
Ext.define('CapsPay.view.setup.feetype.FeeTypeDetailModel', {
	extend : 'Ext.app.ViewModel',
	requires : [ 'CapsPay.model.setup.FeeType' ],
	alias : 'viewmodel.setupfeetypedetailviewmodel',
	stores : {
		/* FeeType store declaration */
		setupFeeTypeList : {
			model : 'CapsPay.model.setup.FeeType',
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
				url : 'feeTypeController/getFeeTypeList',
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
		statusList : {
			fields : [ {
				name : 'id'
			}, {
				name : 'value'
			} ],
			autoLoad : true,
			autoDestroy : true,
			data : [ {
				id : 'A',
				value : 'Active'
			}, {
				id : 'I',
				value : 'Inactive'
			} ]
		},
		employeeTypeList : {
			fields : [ {
				name : 'id'
			}, {
				name : 'value'
			} ],
			autoLoad : true,
			autoDestroy : true,
			data : [ {
				id : 'All',
				value : 'All'
			}, {
				id : 'NonCorporate',
				value : 'Non-Corporate'
			}, {
				id : 'Corporate',
				value : 'Corporate'
			} ]
		},
		rateTypeList : {
			fields : [ {
				name : 'id'
			}, {
				name : 'value'
			} ],
			autoLoad : true,
			autoDestroy : true,
			data : [ {
				id : 'FlatAmount',
				value : 'Flat Amount'
			}, {
				id : 'Percent',
				value : 'Percent'
			}, {
				id : 'PerPaidDay',
				value : 'Per Paid Day'
			}, {
				id : 'PerTimecard',
				value : 'Per Timecard'
			}, {
				id : 'PerPaycheck',
				value : 'Per Paycheck'
			} ]
		},
		onlyForUnionList : {
			model : 'CapsPay.model.setup.FeeType',
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'feeTypeController/getOnlyForUnionList',
				actionMethods : {
					read : 'GET'
				},
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		accountCodeList : {
			model : 'CapsPay.model.setup.FeeType',
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'feeTypeController/getAccountCodeList',
				actionMethods : {
					read : 'GET'
				},
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		contractList : {
			model : 'CapsPay.model.setup.FeeType',
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'feeTypeController/getAccountCodeList',
				actionMethods : {
					read : 'GET'
				},
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		overheadTypeList : {
			model : 'CapsPay.model.setup.FeeType',
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'feeTypeController/getOverheadTypeList',
				actionMethods : {
					read : 'GET'
				},
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	/* declaration end */
	}
});