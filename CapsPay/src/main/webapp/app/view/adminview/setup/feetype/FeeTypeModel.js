/**
 * Admin's setup - FeeType detail viewmodel
 * 
 * @author kshahu
 * 
 */
Ext.define('CapsPay.view.adminview.setup.feetype.FeeTypeModel', {
	extend : 'Ext.app.ViewModel',
	requires : ['CapsPay.model.setup.FeeType', 'CapsPay.model.setup.FeeWorkersCompensation'],
	alias : 'viewmodel.setup-feetype-viewmodel',
	stores : {
		/* FeeType store declaration */
		setupFeeTypeList : {
			model : 'CapsPay.model.setup.FeeType',
			autoLoad : true,
			autoDestroy : true,
			remoteSort : true,
			pageSize : 100,
			startIndex : 0,
			remoteFilter : true,
			sorters : [{
				property : 'feeType',
				direction : 'asc'
			}],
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

		feeWorkersCompensationList : {
			model : 'CapsPay.model.setup.FeeWorkersCompensation',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'feeTypeController/getFeeWcCompList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		statusList : {
			fields : [{
				name : 'id'
			}, {
				name : 'value'
			}],
			autoLoad : true,
			autoDestroy : true,
			data : [{
				id : 'A',
				value : 'Active'
			}, {
				id : 'I',
				value : 'Inactive'
			}]
		},
		employeeTypeList : {
			fields : [{
				name : 'id'
			}, {
				name : 'value'
			}],
			autoLoad : true,
			autoDestroy : true,
			data : [{
				id : 'All',
				value : 'All'
			}, {
				id : 'Non-Corporate',
				value : 'Non-Corporate'
			}, {
				id : 'Corporate',
				value : 'Corporate'
			}]
		},
		rateTypeList : {
			fields : [{
				name : 'id'
			}, {
				name : 'value'
			}],
			autoLoad : true,
			autoDestroy : true,
			data : [{
				id : 'Flat Amount',
				value : 'Flat Amount'
			}, {
				id : 'Percent',
				value : 'Percent'
			}, {
				id : 'Per Paid Day',
				value : 'Per Paid Day'
			}, {
				id : 'Per Timecard',
				value : 'Per Timecard'
			}, {
				id : 'Per Paycheck',
				value : 'Per Paycheck'
			}]
		},
		onlyForUnionList : {
			model : 'CapsPay.model.setup.Union',
			// fields : [{name : 'unionId'},{name : 'unionLocalId'},{name : 'parentUnion'},{name : 'description'}],
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'unionController/getUnionComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		overheadTypeList : {
			model : 'CapsPay.model.setup.OverHeadType',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'overheadTypeController/getOverheadTypeComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		costCodeOverheadTypeList : {
			model : 'CapsPay.model.setup.OverHeadType',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'overheadTypeController/getOverheadTypeComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		uploadFilesOverheadTypeList : {
			model : 'CapsPay.model.setup.OverHeadType',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'overheadTypeController/getOverheadTypeComboList',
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
		debitGlAccountList : {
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
		creditGlAccountList : {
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

		wcTypeComboList : {
			model : 'CapsPay.model.system.WcType',
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'wcTypeController/getWcTypeComboListByContractType',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		
		rebateDebitGlAccountList : {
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
		rebateCreditGlAccountList : {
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
		}
	/* declaration end */
	}
});