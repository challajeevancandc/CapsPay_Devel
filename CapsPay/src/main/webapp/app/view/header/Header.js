/*
 * Header view of the application
 * 
 * @author kshahu
 * */

Ext.define('CapsPay.view.header.Header',{
	extend : 'Ext.form.Panel',
	requires : [ 
			'Ext.panel.Panel',
			'CapsPay.util.Helper',
			'Ext.toolbar.Toolbar',
			'Ext.button.Button',
			'Ext.form.field.ComboBox',
			'Ext.button.Cycle',
			'CapsPay.view.header.HeaderController',
			'CapsPay.view.header.HeaderModel' ],
	xtype : 'app-header',
	controller : 'headerctrl',
	viewModel : {
		type : 'headerviewmodel'
	},
	
	border: 1,
	
	layout : {
		type : 'hbox',
		pack : 'start',
		align : 'center'
	},
	cls: 'headerPort',
	//bodyBorder: 1,
	bodyPadding: 2,	
	items : [
	     {
	    	xtype : 'panel',
			width : 250,
			cls : 'logoCls',
			border: false,
			items : [ {
				xtype : 'image',
				alt : 'Company Logo',
				imgCls: 'logoImgCls',
				width : 150,
				height: 35,
				src : Helper.getAppLogo()
			}]
	    },
		{
			xtype : 'panel',
			border : false,			
			flex : 1,
			layout : {
				type : 'vbox',
				align : 'stretch',
				pack : 'start'
			},			
			items : [	         
	        {
				xtype : 'toolbar',
				//cls : 'appMainHeaderId',
				cls: 'app-header',				
				border: 1,
				layout : {
					type : 'hbox',
					align : 'stretch',
					pack : 'start'
				},
				//enableOverflow : true,
				items : [
			        /*{
						xtype : 'image',
						alt : 'Company Logo',
						imgCls: 'logoImgCls',
						width : 150,
						height: 35,
						src : Helper.getAppLogo()
					},*/
					// change label to display
					// the maintenance message
					{
						xtype : 'label',
						flex : 1,
						id : 'prodMaintenanceMessage',
						html : ''//'<b>Some Message Here!</b>'
					},
					//'-',
					{
						xtype : 'label',
						cls : 'fieldLbl',
						text : 'Welcome: '
					},					
					{
						xtype : 'label',
						cls : 'fieldLbl',
						itemId : 'loggedInUserDisplayLbl',
						text : 'userName'
					},
					'-',
					{
						xtype : 'button',
						border: 0,
						scale: "medium",				
						cls: 'help-icon',
						iconCls: 'x-fa fa-question-circle',
						tooltip : 'Click to see user guide',
						listeners : {
							click : 'onHelpBtnClick'
						}
					},
					'-',
					{
						xtype : 'button',
						border: 0,
						scale: "medium",
						iconCls: 'x-fa fa-sign-out',
						cls: 'logout-icon',
						tooltip : 'Click to log off',
						listeners : {
							click : 'onLogOffBtnClick'
						}
					}					
				]
			}, // First Header Row Ends here
			{
				xtype : 'toolbar',
				cls: 'app-header',	
				border: false,
				bodyPadding: 5,
				// margin: '2 0 0 0',
				//enableOverflow : true,
				// border:false,
				items : [{
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'EOR',
					labelSeparator : '',
					forceSelection : true,
					labelWidth : 30,
					//margin : '0 0 0 10',
					flex : 1,
					maxWidth : 130,
					valueField : 'eorId',
					displayField : 'corpCode',
					queryMode : 'local',
					itemId : 'headerEorComboItemId',
					reference : 'headerEorCombo',
					bind : {
						store : '{eorComboList}'
					},
					listeners : {
						select : 'onEorSelection'
					}
				},
				{
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Client',
					labelSeparator : '',
					labelWidth : 35,
					margin : '0 0 0 10',
					flex : 2,
					valueField : 'clientId',
					displayField : 'clientName',
					queryMode : 'local',
					forceSelection : true,
					itemId : 'headerClientComboItemId',
					reference : 'headerClientCombo',
					bind : {
						store : '{clientComboList}'
					},
					listConfig : {
						minWidth : 350
					},
					listeners : {
						select : 'onClientSelect',
						specialkey : 'onClientEnter'
					}
				},
				{
					xtype : 'combo',
					selectOnFocus : true,
					labelSeparator : '',
					fieldLabel : 'Project',
					margin : '0 0 0 10',
					labelWidth : 45,
					flex : 1.5,
					valueField : 'projectId',
					displayField : 'projectName',
					queryMode : 'local',
					itemId : 'headerProjectComboItemId',
					reference : 'headerProjectCombo',
					bind : {
						store : '{projectComboList}'
					},
					listConfig : {
						minWidth : 300
					},
					listeners : {
						select : 'onProjectSelect'/*,
						specialkey : 'onProjectEnter'*/
					}
				},
				{
					xtype : 'combo',
					selectOnFocus : true,
					labelSeparator : '',
					fieldLabel : 'Batch',
					margin : '0 0 0 10',
					valueField : 'id',
					displayField : 'name',
					labelWidth : 40,
					maxWidth : 180,
					flex : 1,
					value : 'All Batches',
					queryMode : 'local',
					itemId : 'headerBatchTypeItemId',
					reference : 'headerBatchType',
					bind : {
						store : '{batchTypeComboList}'
					},
					listeners : {
						select : 'onBatchTypeSelect'
					}

					/*xtype : 'cycle',
					showText : true,
					menu : {
						items : [ {
							text : 'all batches',
							checked : true
						}, {
							text : 'open batches'
						} ]
					},
					changeHandler : 'onBatchSelectionChange'*/
				},
				{
					xtype : 'combo',
					//selectOnFocus : true,
					labelSeparator : '',
					margin : '0 0 0 10',
					flex : 1,
					maxWidth : 250,
					valueField : 'batchId',
					displayField : 'batchDescription',
					queryMode : 'local',
					itemId : 'headerBatchComboItemId',
					reference : 'headerBatchCombo',
					bind : {
						store : '{batchComboList}'
					},
					listeners : {
						select : 'onBatchSelect',
						specialkey : 'onBatchEnter'
					}
				}
			] // End of 2nd Row Items
		} // End of 2nd Row
	] // End of Items
	}
	], //base items
	listeners : {
		afterrender : 'afterAppHeaderViewRender'
	}
});
