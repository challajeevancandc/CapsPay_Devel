/**
 * New Upload Window
 * 
 * @author shashank
 */

Ext.define('CapsPay.view.common.uploadsearch.UploadToFMSSearch', {
	extend : 'Ext.window.Window',
	requires : ['Ext.toolbar.Paging', 'Ext.grid.Panel','Ext.grid.filters.Filters',
		'Ext.grid.column.Action','Ext.window.Window',
		'CapsPay.view.common.uploadsearch.UploadSearchController',
		'CapsPay.view.common.CustomGrid',
		'CapsPay.view.common.uploadsearch.UploadImportStore','CapsPay.view.common.uploadsearch.FilesUploadedToFMSStore'],
	controller : 'uploadsearch-viewctrl',
	xtype : 'UploadSearchWindow',
	gridReference : 'UploadSearchGrid',
	modal : true,
	autoShow : true,
	closable : false,
	width : 770,
	height : 600,
	title : 'Import File Screen',
	layout : {
		type : 'vbox',
		align : 'stretch',
		pack : 'start'
	},
	items : [{
		xtype : 'filefield',
		fieldLabel : 'Choose file',
		labelWidth : 80,
		margin : '10 0 0 10',
		width : '90%',
		allowBlank : true,
		buttonText : 'Select File...',
		reference : 'importFileRef',
		listeners: {
			change: 'onFileChanges',
			afterrender: function (cmp) {
				cmp.fileInputEl.set({
					multiple: 'multiple'
				});
			}
		}
	}, {
		xtype : 'customgrid',
		reference : 'uploadSearchGrid',
		flex : 1,
		autoScroll : true,
		selType: 'checkboxmodel',
		store : Ext.create('CapsPay.view.common.uploadsearch.UploadImportStore'),
		columns : [{
			text : 'Files',
			width : 700,
			dataIndex : 'fileName'
		}, {
			xtype: 'actioncolumn',
			width: 30,
			menuDisabled: true,
			sortable: false,
			items: [{
				iconCls: 'x-fa fa-trash',
				handler: 'onDecline'
			}]
		}],
		viewConfig: {
			stripeRows: true,
			enableTextSelection: true,
			markDirty: false
		}
	}, {
		xtype: 'grid',
		reference: 'filesUploadedToFMSGrid',
		title: 'Files Uploaded To FMS',
		flex: 1,
		autoScroll: true,
		store: Ext.create('CapsPay.view.common.uploadsearch.FilesUploadedToFMSStore'),
		columns: [{
			xtype: 'rownumberer',
			text: 'S.No',
			width: 50,
			align: 'center'
		},{
			text: 'File Name',
			width: 700,
			dataIndex: 'fileName',
			hidden: false
		}, {
			text: 'File Reference Id',
			width: 350,
			dataIndex: 'fileReferenceId',
			hidden: true
		}],
		viewConfig: {
			stripeRows: true,
			enableTextSelection: true,
			markDirty: false
		}
	}],
	bbar : ['->', {
		xtype : 'button',
		text : 'Upload',
		iconCls: 'x-fa fa-upload',
		//disabled : true,
		reference : 'uploadBtn',
		handler : 'onUploadToFMSClicked'
	},{
		xtype : 'button',
		text : 'Cancel',
		handler : 'onCancelClicked'
	}]
});