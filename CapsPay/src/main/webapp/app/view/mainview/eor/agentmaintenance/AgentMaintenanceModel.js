
/**
 * Main -> EOR - Agent Maintenance detail viewmodel
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.eor.agentmaintenance.AgentMaintenanceModel',
		{
			extend : 'Ext.app.ViewModel',
			alias : 'viewmodel.main-eor-agentmaintenance-viewmodel',
			requires : [ 'CapsPay.model.eor.AgentMaintenance' ],
			stores : {
				agentList : {
					model : 'CapsPay.model.eor.AgentMaintenance',
					autoLoad : true,
					autoDestroy : true,
					remoteSort : true,
					pageSize : 100,//Helper.getDefaultPageSize(),
					startIndex : 0,
					remoteFilter : true,
					sorters : [ {
						property : 'agentName',
						direction : 'asc'
					} ],
					proxy : {
						type : 'ajax',
						url : 'agentMaintenanceController/getAgentMaintenanceList',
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
				}
			}

		});