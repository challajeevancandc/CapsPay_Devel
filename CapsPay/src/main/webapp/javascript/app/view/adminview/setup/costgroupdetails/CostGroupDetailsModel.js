/**
 * Admin's setup - cost group details viewmodel
 * 
 * @author kshahu
 * 
 */
Ext.define('CapsPay.view.adminview.setup.costgroupdetails.CostGroupDetailsModel',
{
	extend : 'Ext.app.ViewModel',
	requires : [ 'CapsPay.model.setup.CostGroupDetail', 'CapsPay.model.setup.CostGroupOverHead', 'CapsPay.model.setup.CostCode' ],
	alias : 'viewmodel.setup-costgroupdetails-viewmodel',
	stores : {
		/* CostGroupDetails store declaration */
		costGroupCostCodeList : {
			model : 'CapsPay.model.setup.CostGroupDetail',
			autoLoad : false,
//			remoteSort : true,
//			remoteFilter : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'costGroupDetailController/getCostGroupCostCodeList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		costGroupOverheadTypeList : {
			model : 'CapsPay.model.setup.CostGroupOverHead',
			autoLoad : false,
//			remoteSort : true,
//			remoteFilter : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'costGroupDetailController/getCostGroupOverheadTypeList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		
		//for Cost  group combo
		costGroupComboList : {
			model : 'CapsPay.model.setup.CostGroup',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'costGroupController/getCostGroupComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		
		categoryTypeComboList : {
			model : 'CapsPay.model.setup.CategoryType',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'categoryTypeController/getCategoryTypeComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		
		categoryTypeComboListByCostGroup : {
			model : 'CapsPay.model.setup.CategoryType',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'categoryTypeController/getCategoryTypeComboListByCostGroup',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		
		overheadTypeComboList : {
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
		
		costCodeList : {
			model : 'CapsPay.model.setup.CostCode',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'costCodeController/getCostCodeComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	/* declaration end */
	}
});