/**
 * This is Batches
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.project.batches.BatchesForm', {
	extend : 'Ext.form.Panel',
	requires : [ 'Ext.form.Panel', 'Ext.button.Button',
			'CapsPay.view.common.CustomTextField' ],
	xtype : 'project-batchesform',
	autoScroll : true,
	bodyPadding : '5 10 5 10',
	fieldDefaults : {
		labelSeparator : ''
	},
	dockedItems : [ {
		xtype : 'toolbar',
		dock : 'top',
		enableOverflow : true,
		defaults : {
			xtype : 'button'
		},
		items : [ {
			text : 'Clear',
			handler : 'onClearBtnClick',
			reference : 'tbClearBtn'
		}, {
			text : 'Save',
			handler : 'onSaveBtnClick',
			iconCls : 'save-icon',
			reference : 'tbSaveBtn'
		}, {
			text : 'Delete',
			handler : 'onDeleteBtnClick',
			iconCls : 'delete-icon',
			reference : 'tbDeleteBtn'
		}, {
			xtype : 'tbseparator',
			reference : 'tbDeleteBtnSep'
		}, {
			text : 'Notes',
			iconCls : 'note-icon',
			handler : 'onNotesBtnClick',
			reference : 'notesBtn'
		}, {
			text : 'Work Batch',
			iconCls : 'timecards-icon',
			handler : 'onWorkBatchBtnClick',
			reference : 'workBatchBtn'
		}, {
			xtype : 'tbseparator',
			reference : 'workBatchBtnSep'
		}, {
			text : 'Copy TimeCards',
			handler : 'onCopyTimeCardsBtnClick',
			reference : 'copyTimeCardsBtn'
		}, {
			xtype : 'tbseparator',
			reference : 'copyTimeCardsBtnSep'
		}, {
			text : 'Copy to diff. Projects',
			handler : 'onCopyToDiffProjectsBtnClick',
			reference : 'copyToDiffProjectsBtn'
		}, {
			xtype : 'tbseparator',
			reference : 'copyToDiffProjectsBtnSep'
		}, {
			text : 'Refresh List',
			handler : 'onRefreshBtnClick',
			reference : 'refreshBtn'
		}		
		]
	} ],
	defaults : {
		xtype : 'customtextfield',
		layout : 'anchor',
		labelWidth : 120
	},
	items : [
	/* hidden field value is used to save the form */
	{
		fieldLabel : 'IdBatches',
		anchor : '40%',
		maxLength : 15,
		hidden : true,
		name : 'id'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'UpdateCount',
		hidden : true,
		name : 'updateCount'
	},
	/* end */
	{
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		// anchor : '80%',
		items : [ {
			xtype : 'displayfield',
			fieldLabel : 'Batch Number'
		}, {
			xtype : 'tbspacer',
			width : 18
		}, {
			xtype : 'displayfield',
			name : 'idbatch'
		}, {
			xtype : 'tbspacer',
			width : 60
		}, {
			xtype : 'displayfield',
			fieldLabel : 'Batch Status'
		}, {
			xtype : 'tbspacer',
			width : 5
		}, {
			xtype : 'displayfield',
			fieldLabel : '',
			name : 'batchStatus',
			value:'Open'
		} ]
	},
	{
		xtype : 'customtextarea',
		fieldLabel : 'Batch Description',
		allowBlank : false,
		anchor : '70%',
		maxWidth : 600,
		maxLength : 255,
		name : 'fringeDescription'
	},
	{
		xtype : 'fieldcontainer',
		anchor : '100%',
		layout : 'hbox',
//		margin : '0 0 0 10',
		items : [ {
			xtype : 'fieldcontainer',
			anchor : '100%',
			layout : 'vbox',
			items : [ {
				xtype : 'datefield',
				fieldLabel : 'Work Start Date',
				labelWidth : 120,
				anchor : '30%',
				maxWidth : 350,
				allowBlank : false,
				name : ''
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Shoot Days',
				labelWidth : 120,
				anchor : '35%',
				maxWidth : 200,
//				bind : {
//					store : '{}'
//				},
//				listConfig : {
//					minWidth : 200
//				},
				valueField : 'id',
				displayField : 'value',
				queryMode : 'local',
				forceSelection : true,
				name : ''
			}]
		}, {
			xtype : 'fieldcontainer',
			anchor : '100%',
			layout : 'vbox',
			// margin : '10 0 0 10',
			items : [{
				xtype : 'datefield',
				fieldLabel : 'Due Date',
				anchor : '35%',
				maxWidth : 250,
				maxLength : 60,
				margin : '0 0 0 10px',
				name : ''
			},  {
				xtype : 'checkbox',
				fieldLabel : 'Pay Premium Overtime',
				inputValue : 1,
				uncheckedValue : 0,
				margin : '0 0 0 10px',
				name : ''
			}]
		},{
			xtype : 'fieldcontainer',
			anchor : '100%',
			layout : 'vbox',
			// margin : '10 0 0 10',
			items : [{
				xtype : 'displayfield',
				fieldLabel : 'Created',
				anchor : '35%',
				margin : '0 0 0 10px',
				name : ''
			},  {
				xtype : 'displayfield',
				fieldLabel : '(Note: this can be overridden on individual timecards)',
				anchor:'35%',
				labelWidth:200,
				margin : '0 0 0 10px'
			}]
		} ]
	},
	{
		xtype : 'fieldcontainer',
		//	                    flex: 1,
		items : [ {
			xtype : 'grid',
//			width : 382,
			height : 150,
			border : true,
			autoScroll : true,
			/*selType: 'cellmodel',
		    plugins: [
		        Ext.create('Ext.grid.plugin.CellEditing', {
		            clicksToEdit: 1
		        })
		    ],*/
			columns : [ {
				text : 'Idbatch Default',
				dataIndex : '',
				flex : 1,
				hidden:true
			},{
				text : 'Idbatch',
				dataIndex : '',
				flex : 1,
				hidden:true
			},{
				text : 'UpdateCount',
				dataIndex : '',
				flex : 1,
				hidden:true
			},{
				text : 'Shoot Date',
				dataIndex : '',
				flex : 1
			},
			{
				text : 'Work Zone',
				dataIndex : '',
				flex : 1
			},{
				text : 'General Crew Call',
				dataIndex : '',
				flex : 1
			},{
				text : 'Ndb',
				dataIndex : '',
				flex : 1
			},{
				text : 'Working Meal',
				dataIndex : '',
				flex : 1
			},{
				text : 'Grace Meal1',
				dataIndex : '',
				flex : 1
			},{
				text : 'Grace Meal2',
				dataIndex : '',
				flex : 1
			},{
				text : 'Grace Wrap',
				dataIndex : '',
				flex : 1
			}]
		} ]
	},
	{
		xtype : 'box',
		hidden : false,
		autoEl : {
			tag : 'hr'
		}
	},
	{
		xtype : 'fieldcontainer',
		anchor : '100%',
		layout : 'hbox',
		items : [ {
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Loction',
			labelWidth : 120,
			anchor : '35%',
			maxWidth : 300,
//			bind : {
//				store : '{}'
//			},
//			listConfig : {
//				minWidth : 200
//			},
			valueField : 'id',
			displayField : 'value',
			queryMode : 'local',
			forceSelection : true,
			name : ''
		},{
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Processing Office',
			labelWidth : 130,
			anchor : '35%',
			maxWidth : 300,
			margin : '0 0 0 10',
//			bind : {
//				store : '{}'
//			},
//			listConfig : {
//				minWidth : 200
//			},
			valueField : 'id',
			displayField : 'value',
			queryMode : 'local',
			forceSelection : true,
			name : ''
		},{
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Office for Invoice',
			labelWidth : 120,
			anchor : '35%',
			maxWidth : 300,
			margin : '0 0 0 10',
//			bind : {
//				store : '{}'
//			},
//			listConfig : {
//				minWidth : 200
//			},
			valueField : 'id',
			displayField : 'value',
			queryMode : 'local',
			forceSelection : true,
			name : ''
		} ]
	},
	{
		xtype : 'fieldcontainer',
		anchor : '100%',
		layout : 'hbox',
		items : [ {
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Batch Type',
			labelWidth : 120,
			anchor : '35%',
			maxWidth : 300,
//			bind : {
//				store : '{}'
//			},
//			listConfig : {
//				minWidth : 200
//			},
			valueField : 'id',
			displayField : 'value',
			queryMode : 'local',
			forceSelection : true,
			name : ''
		},{
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Project Special Rule',
			labelWidth : 130,
			anchor : '35%',
			maxWidth : 300,
			margin : '0 0 0 10',
//			bind : {
//				store : '{}'
//			},
//			listConfig : {
//				minWidth : 200
//			},
			valueField : 'id',
			displayField : 'value',
			queryMode : 'local',
			forceSelection : true,
			name : ''
		} ]
	},
	{
		xtype : 'fieldcontainer',
		anchor : '100%',
		layout : 'hbox',
		defaults : {				
			xtype : 'checkbox',
			inputValue : 1,
			uncheckedValue : 0
		},
		items : [ {
			fieldLabel : 'Waive Map',
			labelWidth : 120,
			anchor : '35%',
			name : ''
		},{
			fieldLabel : 'Ignore Premium OT',
			labelWidth : 130,
			anchor : '35%',
			margin : '0 0 0 30',
			name : ''
		},{
			fieldLabel : 'Ignore Producers Week',
			labelWidth : 150,
			anchor : '35%',
			margin : '0 0 0 40',
			name : ''
		},{
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Work Zone',
			labelWidth : 120,
			anchor : '35%',
			maxWidth : 300,
			margin : '0 0 0 30',
//			bind : {
//				store : '{}'
//			},
//			listConfig : {
//				minWidth : 200
//			},
			valueField : 'id',
			displayField : 'value',
			queryMode : 'local',
			forceSelection : true,
			name : ''
		} ]
	},
	{
		xtype : 'fieldcontainer',
		anchor : '100%',
		layout : 'hbox',
		defaults : {				
			xtype : 'checkbox',
			inputValue : 1,
			uncheckedValue : 0
		},
		items : [ {
			fieldLabel : 'Use French Hours',
			labelWidth : 120,
			anchor : '35%',
			name : ''
		},{
			fieldLabel : 'Allow Walking Meals',
			labelWidth : 130,
			anchor : '35%',
			margin : '0 0 0 30',
			checked : true,
			name : ''
		},{
			fieldLabel : 'Travel at OT Prem Rate',
			labelWidth : 150,
			anchor : '35%',
			margin : '0 0 0 40',
			name : ''
		},{
			fieldLabel : 'Default On-Prod',
			labelWidth : 120,
			anchor : '35%',
			margin : '0 0 0 30',
			name : ''
		}]
	},
	{
		xtype : 'fieldcontainer',
		anchor : '100%',
		layout : 'hbox',
		defaults : {				
			xtype : 'datefield'
		},
		items : [ {
			fieldLabel : 'Fr. Hours Day 1',
			labelWidth : 120,
			anchor : '30%',
			maxWidth : 220,
			name : ''
		},{
			fieldLabel : 'Fr. Hours Day 2',
			labelWidth : 100,
			anchor : '25%',
			maxWidth : 200,
			margin : '0 0 0 10',
			name : ''
		},{
			fieldLabel : 'Fr. Hours Day 3',
			labelWidth : 100,
			anchor : '25%',
			maxWidth : 200,
			margin : '0 0 0 10',
			name : ''
		},{
			fieldLabel : 'Fr. Hours Day 4',
			labelWidth : 100,
			anchor : '25%',
			maxWidth : 200,
			margin : '0 0 0 10',
			name : ''
		}]
	},
	{
		xtype : 'fieldcontainer',
		anchor : '100%',
		layout : 'hbox',
		defaults : {				
			xtype : 'datefield'
		},
		items : [ {
			fieldLabel : 'Fr. Hours Day 5',
			labelWidth : 120,
			anchor : '30%',
			maxWidth : 220,
			name : ''
		},{
			fieldLabel : 'Fr. Hours Day 6',
			labelWidth : 100,
			anchor : '25%',
			maxWidth : 200,
			margin : '0 0 0 10',
			name : ''
		},{
			fieldLabel : 'Fr. Hours Day 7',
			labelWidth : 100,
			anchor : '25%',
			maxWidth : 200,
			margin : '0 0 0 10',
			name : ''
		},{
			xtype : 'checkbox',
			fieldLabel : 'CFWT Exempt',
			labelWidth : 100,
			margin : '0 0 0 10',
			inputValue : 1,
			uncheckedValue : 0,
			name : ''
		}]
	},
	{
		xtype : 'fieldcontainer',
		anchor : '100%',
		layout : 'hbox',
		defaults : {				
			xtype : 'checkbox',
			inputValue : 1,
			uncheckedValue : 0
		},
		items : [ {
			fieldLabel : 'Suppress Regular Pay',
			labelWidth : 140,
			anchor : '30%',
			name : ''
		},{
			fieldLabel : 'Internal Use Only',
			labelWidth : 120,
			anchor : '25%',
			margin : '0 0 0 50',
			checked : true,
			name : ''
		},{
			xtype : 'customtextfield',
			fieldLabel : 'Check Memo',
			labelWidth : 100,
			width : '45%',
			maxWidth : 450,
			margin : '0 0 0 50',
			name : ''
		}]
	},
	{
		xtype : 'fieldcontainer',
		anchor : '100%',
		layout : 'hbox',
		items : [ {
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Client/Production Job Number',
			labelWidth : 120,
			anchor : '30%',
			maxWidth : 450,
			name : ''
		}, {
			xtype : 'tbspacer',
			width : 120
		}, {
			xtype : 'customtextfield',
			fieldLabel : 'Signatory Number',
			labelWidth : 110,
			anchor : '25%',
			maxWidth : 180,
			margin : '5 0 0 10',
			name : ''
		},{
			xtype : 'button',
			iconCls : 'magnifier-icon',
			tooltip : 'Find Signatory',
			margin : '5 5 0 0',
			listeners : {
				click : 'onFindSignatoryBtnClick'
			}
		},{
			xtype : 'customtextfield',
			fieldLabel : 'Check Period Text (Optional)',
			labelWidth : 110,
			anchor : '45%',
			maxWidth : 450,
			margin : '0 0 0 10',
			name : ''
		}]
	},
	{
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		items : [ {
			xtype : 'displayfield',
			labelWidth : 120,
			fieldLabel : 'Last updated By'
		}, {
			xtype : 'displayfield',
			name : 'updateUser'
		}, {
			xtype : 'displayfield',
			labelSeparator : '',
			margin : '0 0 0 10',
			labelWidth : 15,
			fieldLabel : ' @ '
		}, {
			xtype : 'displayfield',
			margin : '0 0 0 10',
			name : 'updateDatetime'
		} ]
	}
 ]
});