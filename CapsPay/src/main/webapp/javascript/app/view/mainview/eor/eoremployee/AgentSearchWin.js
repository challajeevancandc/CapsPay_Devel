/**
 * Agent Search window view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.eoremployee.AgentSearchWin', {
	extend : 'Ext.window.Window',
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
			/*
			 * bind : { store : '{agentSearchList}' },
			 */
			store : {
				fields : [ {
					name : 'id'
				}, {
					name : 'value'
				} ],
				data : [{
					id : 'agentName',
					value : 'Agent Name'
				}, {
					id : 'amAgentNo',
					value : 'Agent Num'
				} ]
			},
			value : 'amAgentNo',
			forceSelection : true,
			width : '30%',
			maxWidth : 150,
			reference : 'agentSearchableFieldCmb'
		}, {
			xtype : 'textfield',
			margin : '0 0 0 10',
			width : '30%',
			maxWidth : 150,
			reference : 'agentSearchTf'
		}, {
			xtype : 'button',
			margin : '0 0 0 10',
			text : 'Submit'
		} ]
	}, {
		xtype : 'grid',
		flex : 1,
		autoScroll : true,
		 title : 'Agent Search Results',
		columns : [ {
			text : 'Agent ID',
			dataIndex : 'idAgent',
			flex : 1,
			minWidth : 150
		}, {
			text : 'Agent Name',
			dataIndex : 'agentName',
			flex : 1,
			minWidth : 150
		}, {
			text : 'Agent Num',
			dataIndex : 'amAgentNo',
			flex : 1,
			minWidth : 150
		}]
	/*,
		bind : {
			store : '{vendorSearchList}'
		}*/
	}

	]
});