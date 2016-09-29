Ext.define('CapsPay.view.adminview.setup.wcgroupdetails.WcGroupDetailImportWindow', {
	extend : 'Ext.window.Window',
	requires : ['CapsPay.view.adminview.setup.wcgroupdetails.WcGroupDetailImportWindowController', 'CapsPay.view.adminview.setup.wcgroupdetails.WcGroupDetailImportStore'],
	controller : 'setup-wcgroupdetails-wcgroupdetailimportwindowcontroller-viewctrl',
	xtype : 'wcGroupDetailImportWindow',
	gridReference : 'wcGroupDetailImportGrid',
	layout : 'border',
	modal : true,
	autoShow : true,
	width : 800,
	height : 500,
	title : 'Import WcGroup Detail',
	layout : {
		type : 'vbox',
		align : 'stretch',
		pack : 'start'
	},
	items : [{
		xtype : 'filefield',
		fieldLabel : 'Choose file',
		labelWidth : 90,
		margin : '10 0 0 10',
		name : 'importFileField',
		width : '90%',
		allowBlank : false,
		regex : /(.)+((\.xls)|(\.xlsx)|(\.csv)(\w)?)$/i,
		regexText : 'Only excel files are accepted',
		buttonText : 'Choose File...',
		reference : 'importFileRef',
		listeners : {
			change : 'onFileChange'
		}
	}, {
		xtype : 'textfield',
		fieldLabel : 'wcGroupDetailId',
		labelWidth : 90,
		hidden : true,
		reference : 'wcGroupDetailIdRef'
	}, {
		xtype : 'grid',
		reference : 'wcGroupDetailImportGrid',
		flex : 1,
		autoScroll : true,

		store : Ext.create('CapsPay.view.adminview.setup.wcgroupdetails.WcGroupDetailImportStore'),

		columns : [{
			xtype : 'rownumberer',
			minWidth : 45,
			resizable : true
		}, {
			text : 'Wc State Id',
			minWidth : 100,
			hidden : true,
			flex : 1,
			dataIndex : 'wcGroupDetailId'
		}, {
			text : 'Wc Code Id',
			minWidth : 100,
			hidden : true,
			flex : 1,
			dataIndex : 'wcCodeId'
		}, {
			text : 'Wc Group Id',
			minWidth : 100,
			hidden : true,
			flex : 1,
			dataIndex : 'wcGroupId'
		}, {
			text : 'WC State',
			minWidth : 100,
			flex : 1,
			dataIndex : 'state'
		}, {
			text : 'W/C Code',
			minWidth : 200,
			flex : 1,
			dataIndex : 'wcCode'
		}, {
			text : 'Is Based On Hours',
			minWidth : 150,
			flex : 1,
			dataIndex : 'isBasedOnHours'
		}, {
			text : 'Is Exclude Corps',
			minWidth : 120,
			flex : 1,
			dataIndex : 'isExcludeCorporations'
		}, {
			text : 'Rate',
			minWidth : 200,
			flex : 1,
			renderer : Ext.util.Format.numberRenderer('0.0000'),
			dataIndex : 'rate'
		}, {
			text : 'Limit',
			minWidth : 200,
			flex : 1,
			renderer : Ext.util.Format.numberRenderer('0.0000'),
			dataIndex : 'limit'
		}, {
			text : 'Effective Date',
			minWidth : 200,
			flex : 1,
			dataIndex : 'effectiveDate'
		}/*, {
			text : 'Sub W/C Code',
			minWidth : 200,
			flex : 1,
			dataIndex : 'subWorkersCompCode'
		}*/]
	}

	],
	bbar : ['->', {
		xtype : 'button',
		text : 'Upload',
		disabled : true,
		reference : 'uploadBtn',
		handler : 'uploadTemplateFile'
	}, {
		xtype : 'button',
		text : 'Cancel',
		handler : 'onCancelClicked'
	}]
});