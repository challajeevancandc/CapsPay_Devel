/**
 * Eor employee Search window view
 * 
 * @author shaun
 */

Ext.define('CapsPay.view.common.uploadsearch.UploadSearch', {
	extend : 'Ext.window.Window',
	requires : ['Ext.toolbar.Paging', 'Ext.grid.Panel','Ext.grid.filters.Filters', 'Ext.grid.column.Action','Ext.window.Window', 'CapsPay.view.common.uploadsearch.UploadSearchController', 'CapsPay.view.common.CustomGrid', 'CapsPay.view.common.uploadsearch.UploadImportStore'],
	controller : 'uploadsearch-viewctrl',
	
	xtype : 'UploadSearchWindow',
	gridReference : 'UploadSearchGrid',
	modal : true,
	autoShow : true,
	closable : false, 
	width : 800,
	height : 500,
	title : 'Directly upload payroll files to CAPS by selecting one or more files <br>Do not forget to notify your coordinator via email upon uploading the documents. You do not need to upload them via our secure portal.<br>Click "Cancel" if you prefer to use the secure portal later. ',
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
		//name : 'importFileField[]',
		width : '90%',
		allowBlank : true,
		buttonText : 'Select File...',
		reference : 'importFileRef',
        listeners: {
           change: 'onFileChange',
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
    	}]
	}],
	bbar : ['->', {
		xtype : 'button',
		text : 'Upload',
		iconCls: 'x-fa fa-upload',
		//disabled : true,
		reference : 'uploadBtn',
		handler : 'onUploadClicked'
	}, {
		xtype : 'button',
		text : 'Cancel',
		handler : 'onCancelClicked'
	}]
});