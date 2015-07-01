/**
 * Admin's setup - DeductionType detail viewmodel
 * 
 * @author kshahu
 * 
 */
Ext.define('CapsPay.view.setup.deductiontypes.DeductionTypeDetailModel', {
	extend : 'Ext.app.ViewModel',
	requires : [ 'CapsPay.model.setup.DeductionType' ],
	alias : 'viewmodel.setupdeductiontypedetailviewmodel',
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
		deductionClassList : {
			model : 'CapsPay.model.setup.DeductionType',
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'deductionTypeController/getDeductionClassList',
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
		payableAccountList : {
			model : 'CapsPay.model.setup.DeductionType',
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'payableAccountController/getPayableAccountList',
				actionMethods : {
					read : 'GET'
				},
				jsonData : true,
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	/* declaration end */
	}
});