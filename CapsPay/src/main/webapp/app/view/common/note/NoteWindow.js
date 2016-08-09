/**
 * Project - batch Note window view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.common.note.NoteWindow', {
	extend : 'Ext.window.Window',
	requires : ['CapsPay.view.common.note.NoteWindowController',
	            'CapsPay.view.common.note.NoteWindowModel' ],
	controller : 'notewin-viewctrl',
	viewModel : {
		type : 'notewin-viewmodel'
	},
	gridReference : 'noteWindowGrid',
	formReference : 'noteWindowForm',
	modal : true,
	autoShow : true,
	width : 730,
	height : 400,
	title : 'Notes',
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [{
	 		xtype : 'fieldcontainer',
			layout : 'hbox',
			hidden : true,
			margin : 10,
			items : [{
				xtype : 'hiddenfield',
				fieldLabel : 'Parent Table',
				name : 'parentTable',
				reference : 'txtParentTable',
				width : '80%'
			},{
				xtype : 'hiddenfield',
				fieldLabel : 'Parent Key',
				name : 'parentKey',
				reference : 'txtParentKey',
				width : '80%'
			}]
		},{
		region : 'center',
		xtype : 'grid',
		reference : 'noteWindowGrid',
		modelName : 'CapsPay.model.common.Notes',
		flex : 1,
		autoScroll : true,
		columns : [{
			xtype : 'rownumberer',
			minWidth : 30
		},{
			text : 'Text Id',
			dataIndex : 'textId',
			minWidth : 100,
			hidden : true
		}, {
			text : 'Parent Table',
			dataIndex : 'parentTable',
			minWidth : 100,
			hidden : true
		}, {
			text : 'Parent Key',
			dataIndex : 'parentKey',
			minWidth : 100,
			hidden : true
		}, {
			text : 'Update Count',
			dataIndex : 'updateCount',
			minWidth : 100,
			hidden : true
		}, {
			text : 'Note',
			dataIndex : 'note',
			minWidth : 350,
			flex : 1
		}, {
			text : 'Show On Invoice',
			dataIndex : 'isShowOnInvoice',
			reference : 'isShowOnInvoiceColumn',
			minWidth : 120
		}, {
			text : 'Date/time',
			dataIndex : 'updateDatetime',
			minWidth : 130
		}, {
			text : 'Added by',
			dataIndex : 'userId',
			minWidth : 130
		} ],
		bind : {
			store : '{noteWindowList}'
		},
		listeners : {
			itemclick : 'onNoteGridSelection'
		}
	}, {
		xtype : 'form',
		region : 'south',
		url : 'noteController/saveOrUpdateNote',
		flex : 2,
		maxHeight : 210,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		reference : 'noteWindowForm',
		layout : 'anchor',
		bodyPadding : 10,
		tbar : [ {
			xtype : 'button',
			text : 'Add note',
			iconCls : 'save-icon',
			handler : 'onAddNoteBtnClick'
		}, {
			xtype : 'button',
			text : 'Refresh List',
			iconCls : 'refresh-icon',
			reference : 'onRefreshBtn',
			handler : 'onRefreshNoteBtnClick'
		} ],
		items : [ {
			xtype : 'hiddenfield',
			fieldLabel : 'Note Id',
			name : 'textId',
			width : '80%'
		},{
			xtype : 'hiddenfield',
			fieldLabel : 'Update Count',
			name : 'updateCount',
			width : '80%'
		},{
			xtype : 'customtextarea',
			fieldLabel : 'Note',
			name : 'note',
			allowBlank : false,
			width : '80%'
		},{
			xtype : 'checkbox',
			inputValue : 1,
			uncheckedValue : 0,
			fieldLabel : 'Show on Invoice',
			reference : 'isShowOnInvoiceCb',
			name : 'isShowOnInvoice',
			width : '80%'
		} ]
	}

	]
});