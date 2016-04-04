/**
 * Vendor Search window view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.eoremployee.AgentSearchWindow', {
	extend : 'Ext.window.Window',
	requires : ['CapsPay.view.mainview.eor.eoremployee.AgentSearchWindowController',
	 			'CapsPay.view.mainview.eor.eoremployee.AgentSearchWindowModel' ],
	controller : 'eor-eoremployee-agentsearch-viewctrl',
	viewModel : {
		type : 'eor-eoremployee-agentsearch-viewmodel'
	},
	xtype : 'agentSearchWindow',
	gridReference : 'agentSearchGrid',
	layout : 'border',
	modal : true,
	autoShow : true,
	width : 800,
	height : 500,
	title : 'Agent Search',
	layout : {
		type : 'vbox',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		xtype : 'fieldcontainer',
		layout : 'hbox',
		margin : 10,
		items : [ {
			xtype : 'combo',
			selectOnFocus : true,
			valueField : 'id',
			displayField : 'value',
			queryMode : 'local',
			bind : { 
				store : '{agentComboList}' 
			},
			value : 'agentNumber',
			forceSelection : true,
			width : '30%',
			maxWidth : 150,
			reference : 'agentSearchableFieldCmb'
		}, {
			xtype : 'textfield',
			margin : '0 0 0 10',
			width : '30%',
			maxWidth : 150,
			name : 'agentName',
			reference : 'txtAgentNumber',
			listeners : {
				specialkey : 'onEnterClick'
			}
		}, {
			xtype : 'button',
			margin : '0 0 0 10',
			text : 'Submit',
			handler : 'onAgentSearchBtnClick'
		} ]
	}, {
		xtype : 'grid',
		reference : 'agentSearchGrid',
		modelName : 'CapsPay.model.eor.Agent',
		flex : 1,
		autoScroll : true,
		 title : 'Agent Search Results',
		columns : [ {
			xtype : 'rownumberer'
		}, {
			text : 'Agent Id',
			dataIndex : 'agentId',
			minWidth : 100
		}, {
			text : 'Agent Num',
			dataIndex : 'agentNumber',
			flex : 1,
			minWidth : 150
		},{
			text : 'Agent Name',
			dataIndex : 'agentName',
			flex : 1,
			minWidth : 150
		}],
		bind : {
			store : '{agentSearchList}'
		},
		listeners : {
			itemdblclick : 'onGridRecordSelect'
		}
	}

	]
});