/**
 * Signatory Search window view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.common.signatory.SignatorySearchWindow', {
	extend : 'Ext.window.Window',
	requires : ['CapsPay.view.common.signatory.SignatorySearchWindowController',
	 			'CapsPay.view.common.signatory.SignatorySearchWindowModel' ],
	controller : 'common-signatory-signatorysearch-viewctrl',
	viewModel : {
		type : 'common-signatory-signatorysearch-viewmodel'
	},
	//parentViewController : null,
	xtype : 'signatorySearchWindow',
	gridReference : 'signatorySearchGrid',
	layout : 'border',
	modal : true,
	autoShow : true,
	width : 800,
	height : 500,
	title : 'Signatories',
	layout : {
		type : 'vbox',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		xtype : 'customgrid',
		reference : 'signatorySearchGrid',
		enableGridFilter : true,
		modelName : 'CapsPay.model.setup.SignatoryMaintenance',
		flex : 1,
		autoScroll : true,
		tbar : [ {
			xtype : 'button',
			text : 'Refresh',
			iconCls : 'refresh-icon',
			handler : 'onRefreshBtnClick',
			reference : 'refreshBtn'
		}],
		columns : [ {
			xtype : 'rownumberer',
			minWidth : 30
		},{
			text : 'Signatory Name',
			dataIndex : 'signatoryName',
			flex : 1,
			minWidth : 150,
			filterField:true
		}, {
			text : 'Signatory Number',
			dataIndex : 'signatoryNumber',
			flex : 1,
			minWidth : 200,
			filterField:true
		}, {
			text : 'City',
			dataIndex : 'city',
			flex : 1,
			minWidth : 100,
			filterField:true
		}, {
			text : 'State',
			dataIndex : 'state',
			flex : 1,
			minWidth : 100,
			filterField:true
		} ],
		bind : {
			store : '{signatorySearchList}'
		},
		listeners : {
			itemdblclick : 'onGridRecordSelect'
		}
	}
	]
});