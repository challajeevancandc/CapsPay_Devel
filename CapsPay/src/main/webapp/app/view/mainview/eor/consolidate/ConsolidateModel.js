/**
 * Main -> EOR - consolidate detail viewmodel.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.eor.consolidate.ConsolidateModel',
		{
			extend : 'Ext.app.ViewModel',
			alias : 'viewmodel.main-eor-consolidate-viewmodel',
			requires : [ 'CapsPay.model.eor.Consolidate',
					'CapsPay.model.setup.Office' ],
			stores : {
				consolidateBatchList : {
					model : 'CapsPay.model.eor.Consolidate',
					autoLoad : false,
					autoDestroy : true,
					remoteSort : true,
					pageSize : 100,//Helper.getDefaultPageSize(),
					startIndex : 0,
					remoteFilter : false,
/*					sorters : [ {
						property : 'agentName',
						direction : 'asc'
					} ],*/
					proxy : {
						type : 'ajax',
						url : 'consolidateController/getConsolidatedBatchList',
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
				/*consolidateBatchList : {
					model : 'CapsPay.model.eor.Consolidate',
					autoLoad : true,
					autoDestroy : true,
					remoteSort : false,
					pageLimit : 100,//Helper.getDefaultPageSize(),
					pageOffset : 0,
					remoteFilter : false,
					sorters : [ {
						property : 'invoiceGroupId',
						direction : 'asc'
					} ],
					proxy : {
						type : 'ajax',
						url : 'consolidateController/getConsolidatedBatchList',
						rsimpleSortMode : false,
						startParam : 'pageOffset',
						limitParam : 'pageLimit',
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
				},*/
				
				consolidateOfficeComboList : {
					model : 'CapsPay.model.setup.Office',
					autoLoad : true,
					proxy : {
						extraParams:{
							isVirtualOffice : 1
						},
						type : 'ajax',
						url : 'officeController/getOfficeComboList',
						reader : {
							type : 'json',
							rootProperty : ''
						}
					}
				},
				/*consolidateOfficeComboList : {
					model : 'CapsPay.model.setup.Office',
					autoLoad : true,
					proxy : {
						extraParams:{
							isVirtualOffice : 1
						},
						type : 'ajax',
						url : 'officeController/getOfficeComboList',
						reader : {
							type : 'json',
							rootProperty : ''
						}
					}
				},*/
				consolidateClientParentComboList : {
					model : 'CapsPay.model.setup.Office',
					autoLoad : true,
					proxy : {
						type : 'ajax',
						url : 'clientController/clientHeaderComboList',
						reader : {
							type : 'json',
							rootProperty : ''
						}
					}
				},
				consolidateBillingPoolComboList : {
					model : 'CapsPay.model.setup.Office',
					autoLoad : true,
					proxy : {
						type : 'ajax',
						url : 'clientBillingPoolController/getClientBillingPoolComboList',
						reader : {
							type : 'json',
							rootProperty : ''
						}
					}
				}
			}

		});