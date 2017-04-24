/**
 * CPJN Search window view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.invoicing.CPJNSearchWindow', {
	extend : 'Ext.window.Window',
	requires : ['CapsPay.view.mainview.eor.invoicing.CPJNSearchWindowController', 'CapsPay.view.mainview.eor.invoicing.CPJNSearchWindowModel'],
	controller : 'eor-invoicing-cpjnsearch-viewctrl',
	viewModel : {
		type : 'eor-invoicing-cpjnsearch-viewmodel'
	},
	// parentViewController : null,
	xtype : 'cpjnSearchWindow',
	gridReference : 'cpjnSearchGrid',
	layout : 'border',
	modal : true,
	autoShow : true,
	width : 800,
	height : 500,
	title : 'CPJN Search',
	layout : {
		type : 'vbox',
		align : 'stretch',
		pack : 'start'
	},
	items : [{
		xtype : 'fieldcontainer',
		layout : 'hbox',
		margin : 10,
		items : [{
			xtype : 'combo',
			selectOnFocus : true,
			valueField : 'id',
			displayField : 'value',
			queryMode : 'local',
			bind : {
				store : '{cpjnComboList}'
			},
			value : 'productionJobNumber',
			forceSelection : true,
			width : '30%',
			maxWidth : 150,
			reference : 'cpjnSearchableFieldCmb'
		}, {
			xtype : 'textfield',
			margin : '0 0 0 10',
			width : '30%',
			maxWidth : 150,
			name : 'productionJobNumber',
			reference : 'txtclientProductionJobNumber',
			listeners : {
				specialkey : 'onEnterClick'
			}
		}, {
			xtype : 'button',
			margin : '0 0 0 10',
			text : 'Submit',
			handler : 'onCPJNSearchBtnClick'
		}]
	}, {
		xtype : 'grid',
		reference : 'cpjnSearchGrid',
		modelName : 'CapsPay.model.client.ClientProdJobNumber',
		flex : 1,
		autoScroll : true,
		title : 'CPJN Search Results',
		columns : [{
			text : 'CPJN',
			dataIndex : 'productionJobNumber',
			flex : 1,
			minWidth : 150
		}, {
			text : 'Description',
			dataIndex : 'productionJobNumberDescription',
			flex : 1,
			minWidth : 200
		}],
		bind : {
			store : '{cpjnSearchList}'
		},
		listeners : {
			itemdblclick : 'onGridRecordSelect'
		}
	}

	]
});