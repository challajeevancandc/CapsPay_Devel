/**
 * Admin's setup - cost group details viewmodel
 * 
 * @author svangara
 * 
 */
Ext.define('CapsPay.view.mainview.eor.eoremployee.AgentSearchWindowModel',
{
	extend : 'Ext.app.ViewModel',
	requires : ['CapsPay.model.eor.Agent' ],
	alias : 'viewmodel.eor-eoremployee-agentsearch-viewmodel',
	stores : {
		/* agent store declaration */
		agentSearchList : {
			model : 'CapsPay.model.eor.Agent',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'agentController/getAgentList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		
		// for Agent Combo
		agentComboList : {
			fields : [ 'id', 'value' ],
			data : [ {
				"id" : "agentNumber",
				"value" : "Agent Num"
			}, {
				"id" : "agentName",
				"value" : "Agent Name"
			}
			// ...
			]
		}
	/* declaration end */
	}
});