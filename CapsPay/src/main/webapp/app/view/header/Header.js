/*
 * Header view of the application
 * 
 * @author kshahu
 * */

Ext.define('CapsPay.view.header.Header', {
	extend : 'Ext.form.Panel',
	requires : ['Ext.panel.Panel', 'CapsPay.util.Helper', 'Ext.toolbar.Toolbar', 'Ext.button.Button', 'Ext.form.field.ComboBox', 'Ext.button.Cycle', 'CapsPay.view.header.HeaderController', 'CapsPay.view.header.HeaderModel'],
	xtype : 'app-header',
	controller : 'headerctrl',
	viewModel : {
		type : 'headerviewmodel'
	},

	id : 'headerPanel',
	// title: 'CAPS',
	// cls: 'headerPort',
	// bodyBorder: 1,
	serverEnv	iconCls : 'capsLogo',
	header: {
		cls:  == 'PROD' ? 'capsPayHeader' : 'capsPayHeaderTest',
		title: serverEnv == 'PROD' ? '' : serverEnv		
	},
	bodyPadding : 2,
	tools : [{
		xtype : 'label',
		flex : 1,
		padding : 5,
		cls : 'welcomeText',
		id : 'prodMaintenanceMessage',
		html : ''// '<b>Some Message Here!</b>'
	}, {
		xtype : 'label',
		padding : 5,
		cls : 'welcomeText',
		text : 'Welcome: '
	}, {
		xtype : 'label',
		cls : 'welcomeText',
		margin : 5,
		padding : 5,
		itemId : 'loggedInUserDisplayLbl',
		text : 'userName'
	}, {
		xtype: 'button',
		scale: 'medium',
		tabIndex: -1,
		text: 'api-doc',  // Replacing iconCls with the word 'Swagger'
		tooltip: 'Click to see Swagger documentation',
		hidden: (serverEnv === 'PROD'),
		listeners: {
			click: function() {
				// Open the Swagger URL when the button is clicked
				window.open('/CapsPay/swagger-ui.html', '_blank'); // Only the relative path
			}
		}
	}, {
		xtype : 'button',
		scale : 'medium',
		// type: 'logout',
		tabIndex: -2,
		iconCls : 'x-fa fa-question-circle',
		tooltip : 'Click to see user guide',
		listeners : {
			click : 'onHelpBtnClick'
		}
	}, {
		xtype : 'button',
		scale : 'medium',
		// type: 'logout',
		tabIndex: -3,
		iconCls : 'x-fa fa-sign-out',
		tooltip : 'Click to log off',
		listeners : {
			click : 'onLogOffBtnClick'
		}
	}],
	dockedItems : [{
		xtype : 'toolbar',
		id : 'headerToolbar',
		ui : 'custom',
		margin : 0,
		padding : 3,
		dock : 'top',
		items : ['->', {
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'EOR',
			labelSeparator : '',
			forceSelection : true,
			labelWidth : 30,
			// margin : '0 0 0 10',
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
		}, {
			xtype : 'displayfield',
			fieldLabel : 'blank',
			labelWidth : 30,
			flex : 1,
			maxWidth : 130,
			hidden : true,
			cls : 'displayfieldCls',
			reference : 'headerEorComboDspField',
			labelStyle : 'visibility:hidden;'
		},
		/*
		 * { xtype : 'displayfield', fieldLabel : 'EOR', labelWidth : 30, flex : 1, maxWidth : 130, hidden : true, fieldCls : 'displayfield-headerCombos', itemId : 'headerEorComboDspFieldItemId', reference : 'headerEorComboDspField' },
		 */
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
		}, {
			xtype : 'displayfield',
			fieldLabel : 'Client',
			// labelSeparator : '',
			labelWidth : 35,
			margin : '0 0 0 10',
			flex : 2,
			hidden : true,
			fieldCls : 'displayfield-headerCombos',
			itemId : 'headerClientComboDspFieldItemId',
			reference : 'headerClientComboDspField'
		}, {
			xtype : 'combo',
			selectOnFocus : true,
			forceSelection : true,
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
				select : 'onProjectSelect',
				specialkey : 'onProjectEnter'
			}
		}, {
			xtype : 'displayfield',
			// labelSeparator : '',
			fieldLabel : 'Project',
			margin : '0 0 0 10',
			labelWidth : 45,
			flex : 1.5,
			hidden : true,
			fieldCls : 'displayfield-headerCombos',
			itemId : 'headerProjectComboDspFieldItemId',
			reference : 'headerProjectComboDspField'
		}, {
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

		/*
		 * xtype : 'cycle', showText : true, menu : { items : [ { text : 'all batches', checked : true }, { text : 'open batches' } ] }, changeHandler : 'onBatchSelectionChange'
		 */
		}, {
			xtype : 'combo',
			// selectOnFocus : true,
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
				change : 'onBatchChange',
				specialkey : 'onBatchEnter'
			}
		}]
	// End of 2nd Row Items
	}],

	listeners : {
		afterrender : 'afterAppHeaderViewRender'
	}
});
