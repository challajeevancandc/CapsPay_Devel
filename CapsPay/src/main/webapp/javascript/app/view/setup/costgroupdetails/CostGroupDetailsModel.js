/**
 * Admin's setup - cost group details viewmodel
 * 
 * @author kshahu
 * 
 */
Ext.define('CapsPay.view.setup.costgroupdetails.CostGroupDetailsModel',
				{
					extend : 'Ext.app.ViewModel',
					requires : [ 'CapsPay.model.setup.CostGroupDetail' ],
					alias : 'viewmodel.setup-costgroupdetails-viewmodel',
					stores : {
						/* CostGroupDetails store declaration */
						CostGroupCostCodeList : {
							model : 'CapsPay.model.setup.CostGroupDetail',
							autoLoad : false,
							remoteSort : true,
							remoteFilter : true,
							autoDestroy : true,
							proxy : {
								type : 'ajax',
								url : 'costGroupCostCodeController/getCostGroupCostCodeList',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						},
						CostGroupOverheadTypeList : {
							model : 'CapsPay.model.setup.CostGroupDetail',
							autoLoad : false,
							remoteSort : true,
							remoteFilter : true,
							autoDestroy : true,
							proxy : {
								type : 'ajax',
								url : 'costGroupOverheadTypeController/getCostGroupOverheadTypeList',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						},
						
						categoryList : {
							model : 'CapsPay.model.setup.CategoryType',
							autoLoad : true,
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
						costGroupList : {
							model : 'CapsPay.model.setup.CostGroup',
							autoLoad : true,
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
						overheadTypeList : {
							model : 'CapsPay.model.setup.OverHeadType',
							autoLoad : true,
							autoDestroy : true,
							proxy : {
								type : 'ajax',
								url : 'overheadTypeController/getOverheadTypeComboList',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						}
					/* declaration end */
					}
				});