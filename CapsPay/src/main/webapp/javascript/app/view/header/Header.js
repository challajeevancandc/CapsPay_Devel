/*
 * Header view of the application
 * 
 * */

Ext.define('CapsPay.view.header.Header', {
	extend : 'Ext.toolbar.Toolbar',
	requires : [ 'Ext.toolbar.Toolbar', 'Ext.button.Button',
			'Ext.form.field.ComboBox', 'Ext.button.Cycle',
			'CapsPay.view.header.HeaderModel',
			'CapsPay.view.header.HeaderController' ],
	xtype : 'app-header',
	controller : 'headerctrl',
	viewModel : {
		type : 'headerviewmodel'
	},
	layout : {
		type : 'hbox',
		pack : 'start',
		align : 'stretch'
	},
	id : 'appHeaderId',
	// enableOverflow:true,
	items : [
	// '->',

	{

		xtype : 'combo',
		fieldLabel : 'EOR',
		valueField : 'id',
		forceSelection : true,
		labelWidth : 30,
		flex : 1,
		displayField : 'corpCode',
		queryMode : 'local',
		reference : 'eorListCmb',
		bind : {
			store : '{eorList}'
		},
		listeners : {
			select : 'onEORSelection'
		}
	}, {
		xtype : 'combo',
		fieldLabel : 'Client',
		valueField : 'id',
		labelWidth : 35,
		flex : 2,
		displayField : 'name',
		queryMode : 'local',
		reference : 'cmbHeaderClientList',
		bind : {
			store : '{clientList}'
		},
		listeners : {
			change : 'onClientChange'
		}
	}, {
		xtype : 'combo',
		fieldLabel : 'Project',
		valueField : 'id',
		labelWidth : 45,
		flex : 1.5,
		displayField : 'name',
		queryMode : 'local',
		reference : 'cmbHeaderProjectList',
		bind : {
			store : '{projectList}'
		},
		listeners : {
			change : 'onProjectChange'
		}
	}, {
		xtype : 'cycle',
		showText : true,
		menu : {
			items : [ {
				text : 'all batches',
				checked : true
			}, {
				text : 'open batches'
			} ]
		},
		changeHandler : 'onBatchSelectionChange'
	}, {
		xtype : 'combo',
		valueField : 'id',
		flex : 1.5,
		displayField : 'value',
		queryMode : 'local',
		reference : 'cmbHeaderBatchList',
		bind : {
			store : '{batchList}'
		},
		listeners : {
			change : 'onBatchChange'
		}
	}

	]

});

/*Ext.define('CapsPay.view.header.Header', {
 extend : 'Ext.toolbar.Toolbar',
 requires : [ 'Ext.toolbar.Toolbar', 'Ext.button.Button',
 'Ext.form.field.ComboBox', 'Ext.button.Cycle',
 'CapsPay.view.header.HeaderModel',
 'CapsPay.view.header.HeaderController' ],
 xtype : 'app-header',
 controller : 'headerctrl',
 viewModel : {
 type : 'headerviewmodel'
 },
 layout : {
 type : 'hbox',
 pack : 'start',
 align : 'stretch'
 },
 // enableOverflow:true,
 items : [ {
 xtype : 'label',
 width : 250
 },
 // '->',

 {
 xtype : 'combo',
 fieldLabel : 'EOR',
 valueField : 'id',
 labelWidth : 30,
 flex : 1,
 displayField : 'name',
 queryMode : 'local',
 reference : 'eorListCmb',
 bind : {
 store : '{eorList}'
 },
 listeners : {
 select : 'onEORSelection'
 }
 }, {
 xtype : 'combo',
 fieldLabel : 'Client',
 valueField : 'id',
 labelWidth : 35,
 flex : 2,
 displayField : 'name',
 queryMode : 'local',
 bind : {
 store : '{clientList}'
 },
 listeners : {
 change : 'onClientChange'
 }
 }, {
 xtype : 'combo',
 fieldLabel : 'Project',
 valueField : 'id',
 labelWidth : 45,
 flex : 1.5,
 displayField : 'name',
 queryMode : 'local',
 bind : {
 store : '{projectList}'
 },
 listeners : {
 change : 'onProjectChange'
 }
 }, {
 xtype : 'cycle',
 showText : true,
 menu : {
 items : [ {
 text : 'all batches',
 checked : true
 }, {
 text : 'open batches'
 } ]
 },
 changeHandler : 'onBatchSelectionChange'
 }, {
 xtype : 'combo',
 valueField : 'id',
 flex : 1.5,
 displayField : 'value',
 queryMode : 'local',
 bind : {
 store : '{batchList}'
 },
 listeners : {
 change : 'onBatchChange'
 }
 } ]

 });*/