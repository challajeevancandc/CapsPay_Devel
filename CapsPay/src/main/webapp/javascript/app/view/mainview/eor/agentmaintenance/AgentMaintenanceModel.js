/**
 * Main -> EOR - Agent Maintenance detail viewmodel
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.eor.agentmaintenance.AgentMaintenanceModel',
		{
			extend : 'Ext.app.ViewModel',
			alias : 'viewmodel.main-eor-agentmaintenance-viewmodel',
			requires : [ 'CapsPay.model.eor.Agent' ],
			stores : {
				agentList : {
					model : 'CapsPay.model.eor.Agent',
					autoLoad : true,
					remoteSort : true,
					autoDestroy : true,
					startIndex : 0,
					sorters : [ {
						property : 'agentName',
						direction : 'Asc'
					} ],
					pageSize : 100,
					proxy : {
						type : 'ajax',
						url : 'agentMaintenanceController/getAgentList',
						simpleSortMode : true,
						startParam : 'startIndex',
						limitParam : 'pageSize',
						sortParam : 'sortColumn',
						directionParam : 'sortDirection',
						reader : {
							type : 'json',
							rootProperty : ''
						}
					}
				}

			}

		});