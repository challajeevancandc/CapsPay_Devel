/**
 * Admin's setup - cost group detail viewmodel
 * 
 * @author kshahu
 * 
 */
Ext.define('CapsPay.view.adminview.setup.costgroup.CostGroupModel', {
	extend : 'Ext.app.ViewModel',
	requires : [ 'CapsPay.model.setup.CostGroup' ],
	alias : 'viewmodel.setup-costgroup-viewmodel',
	stores : {
		/* CostGroup store declaration */
		setupCostGroupList : {
			model : 'CapsPay.model.setup.CostGroup',
			autoLoad : true,
			autoDestroy : true,
			remoteSort : true,
			pageSize : 100,
			startIndex : 0,
			remoteFilter : false,
			sorters : [ {
				property : 'description',
				direction : 'asc'
			} ],
			proxy : {
				type : 'ajax',
				url : 'costGroupController/getCostGroupList',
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
	/* declaration end */
	}
});