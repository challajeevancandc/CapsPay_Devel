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
					alias : 'viewmodel.setupcostgroupdetailsviewmodel',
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
						overheadTypeList : {
							model : 'CapsPay.model.setup.CostGroupDetail',
							autoLoad : false,
							autoDestroy : true,
							proxy : {
								type : 'ajax',
								url : 'costGroupOverheadTypeController/getOverheadTypeList',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						},
						categoryList : {
							model : 'CapsPay.model.setup.CostGroupDetail',
							autoLoad : false,
							autoDestroy : true,
							proxy : {
								type : 'ajax',
								url : 'costGroupOverheadTypeController/getCategoryList',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						},
						costGroupList : {
							model : 'CapsPay.model.setup.CostGroupDetail',
							autoLoad : false,
							autoDestroy : true,
							proxy : {
								type : 'ajax',
								url : 'costGroupOverheadTypeController/getCostGroupList',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						}
					/* declaration end */
					}
				});