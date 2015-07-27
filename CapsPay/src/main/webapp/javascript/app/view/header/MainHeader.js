/*
 * Header view of the application
 * 
 * */

Ext.define('CapsPay.view.header.MainHeader', {
	extend : 'Ext.toolbar.Toolbar',
	requires : [ 'Ext.toolbar.Toolbar', 'Ext.button.Button',
			'Ext.form.field.ComboBox', 'Ext.button.Cycle',
			'CapsPay.view.header.TopHeader', 'CapsPay.view.header.Header' ],
	xtype : 'app-mainheader',
	controller : 'headerctrl',
	viewModel : {
		type : 'headerviewmodel'
	},
	layout : {
		type : 'hbox',
		pack : 'start',
		align : 'stretch'
	},
//	id : 'appHeaderId',
	// enableOverflow:true,
	items : [
	// '->',
	{
		xtype : 'panel',
		width : 250,
		cls:'logoCls',
		//layout:'fit',
		//html:'logo'
		//style:'text-align:center;vertical-align:middle !important;',
		items : [ {
			//cls:'logoCls',
			xtype : 'image',
			width:150,
			src : '../CapsPay/resources/images/logo.png'//,
		//width:250,
		//height:25
		} ]

	}, {
		xtype : 'panel',
		border : false,
		flex : 1,
		layout : {
			type : 'vbox',
			align : 'stretch',
			pack : 'start'
		},
		items : [ {
			xtype : 'toolbar',
			cls:'appMainHeaderId',
			//border:false,
			items : [

			'->', {
				xtype : 'label',
				cls : 'fieldLbl',
				text : 'Welcome : '
			}, {
				xtype : 'label',
				cls : 'fieldLbl',
				itemId : 'loggedInUserDisplayLbl',
				text : 'userName'
			}, {
				xtype : 'tbspacer',
				width : 10
			}, {
				xtype : 'button',
				//			    		text:'Logoff',
				iconCls : 'logout-icon',
				tooltip : 'click to log off',
				listeners : {
					click : 'onLogOffBtnClick'
				}
			}, {
				xtype : 'tbspacer'//,
				//width : 10
			}, {
				xtype : 'button',
				//			    		text:'Help',
				iconCls : 'help-icon',
				tooltip : 'click to see user guide',
				listeners : {
					click : 'onHelpBtnClick'
				}
			}

			]
		}, {
			xtype : 'toolbar',
			cls:'appMainHeaderId',
			//border:false,
			items : [ {
				xtype : 'combo',
				fieldLabel : 'EOR',
				valueField : 'id',
				forceSelection : true,
				labelWidth : 30,
				flex : 1,
				displayField : 'corpCode',
				queryMode : 'local',
				itemId:'eorListCmbId',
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
				labelWidth : 35,
				flex : 2,
				valueField : 'id',
				displayField : 'clientName',
				queryMode : 'local',
				forceSelection : true,
				bind : {
					store : '{clientComboList}'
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
			}

			]
		}

		]
	}

	]

});
