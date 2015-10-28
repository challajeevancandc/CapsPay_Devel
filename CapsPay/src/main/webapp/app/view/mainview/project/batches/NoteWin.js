/**
 * Project - batch Note window view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.project.batches.NoteWin', {
	extend : 'Ext.window.Window',
	requires : [ 'CapsPay.view.mainview.project.batches.NoteWinModel',
	             'CapsPay.view.mainview.project.batches.PopupWinController' ],
	controller : 'project-popupwin-viewctrl',
	viewModel : {
		type : 'project-notewin-viewmodel'
	},
	modal : true,
	autoShow : true,
	width : 700,
	height : 400,
	title : 'Notes',
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		region : 'center',
		xtype : 'grid',
		reference : 'batchNoteListGrid',
		flex : 1,
		autoScroll : true,
		columns : [ {
			text : 'IdText',
			dataIndex : 'idText',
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
			dataIndex : 'showOnInvoice',
			minWidth : 120
		}, {
			text : 'Date/time',
			dataIndex : 'createdDatetime',
			minWidth : 130
		}, {
			text : 'Added by',
			dataIndex : 'addedBy',
			minWidth : 130
		} ],
		bind : {
			store : '{batchNoteList}'
		}
	}, {
		xtype : 'form',
		region : 'south',
		flex : 1,
		reference : 'batchNoteForm',
		bodyPadding : 5,
		tbar : [ {
			xtype : 'button',
			text : 'Add note',
			iconCls : 'save-icon',
			handler : 'onAddNoteBtnClick'
		}, {
			xtype : 'button',
			text : 'Refresh List',
			iconCls : 'refresh-icon',
			handler : 'onRefreshNoteBtnClick'
		} ],
		items : [ {
			xtype : 'customtextarea',
			fieldLabel : 'Note',
			allowBlank : false,
			width : '80%'
		} ]
	}

	]
});