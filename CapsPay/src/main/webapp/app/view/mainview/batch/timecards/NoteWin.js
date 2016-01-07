/**
 * Batch - Timecard Note window view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.batch.timecards.NoteWin', {
	extend : 'Ext.window.Window',
	requires : [ 'CapsPay.view.mainview.batch.timecards.PopupWinController',
			'CapsPay.view.mainview.batch.timecards.NoteWinModel' ],
	controller : 'batch-popupwin-viewctrl',
	viewModel : {
		type : 'batch-notewin-viewmodel'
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
		reference : 'timecardNoteListGrid',
		flex : 1,
		autoScroll : true,
		columns : [ {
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
			text : 'Note',
			dataIndex : 'note',
			minWidth : 350,
			flex : 1
		}, {
			text : 'Update Count',
			dataIndex : 'updateCount',
			minWidth : 100,
			hidden : true
		}, {
			text : 'Show On Invoice',
			dataIndex : 'isShowOnInvoice',
			minWidth : 100,
			hidden : true
		}, {
			text : 'Date/time',
			dataIndex : 'updateDatetime',
			minWidth : 150
		}, {
			text : 'Added by',
			dataIndex : 'userId',
			minWidth : 150
		} ],
		bind : {
			store : '{timecardNoteList}'
		}
	}, {
		xtype : 'form',
		region : 'south',
		flex : 1,
		reference : 'timecardNoteForm',
		bodyPadding : 5,
		tbar : [ {
			xtype : 'button',
			text : 'Add note',
			iconCls : 'save-icon',
			handler : 'onAddNoteBtnClick',
			hidden : true
		}, {
			xtype : 'button',
			text : 'Refresh List',
			iconCls : 'refresh-icon',
			handler : 'onRefreshNoteBtnClick'
		} ],
		items : [ {
			xtype : 'customtextarea',
			fieldLabel : 'Note',
			labelSeparator : '',
			allowBlank : false,
			width : '80%'
		} ]
	}

	]
});