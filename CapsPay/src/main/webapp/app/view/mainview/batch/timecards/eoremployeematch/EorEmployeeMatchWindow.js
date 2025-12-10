/**
 * Eor employee Search window view
 * 
 * @author kamal
 */

Ext.define('CapsPay.view.mainview.batch.timecards.eoremployeematch.EorEmployeeMatchWindow', {
	extend : 'Ext.window.Window',
	requires : ['CapsPay.view.mainview.batch.timecards.eoremployeematch.EorEmployeeMatchWindowController', 'CapsPay.view.mainview.batch.timecards.eoremployeematch.EorEmployeeMatchWindowModel'],
	controller : 'batch-employeematchwindow-viewctrl',
	viewModel : {
		type : 'batch-employeematchwindow-viewmodel'
	},
	modal : true,
	autoShow : false,
	width : 980,
	height : 600,
	
	title : 'Eor Employee Match',
	layout : {
		type : 'vbox',
		align : 'stretch',
		pack : 'start'
	},
	items : [
	 {
		 xtype: 'grid',
		 reference: 'match',
		 flex : 1,
		 autoScroll : true,
		 reference: 'unmatchedEmployeeList',
		 title : 'Employees with no EorEmployee match',
		 columns : [{
		 	xtype : 'rownumberer',
			width : 40,
			resizable : true
		 }, {
			text : 'Last Name',
			dataIndex : 'lastName',
			minWidth : 150,
			flex : 1
		 }, {
			text : 'First Name',
			dataIndex : 'firstName',
			flex : 1,
			minWidth : 150		 
		 }, {
			text : 'SSN',
			dataIndex : 'ssn',
			flex : 1,
			minWidth : 150
		 }],
		 bind : {
			 store : '{unmatchedEorEmployeeMatchList}'
		 },
		 listeners : {
			 itemclick : 'onUnmatchedEmployeeSelection'
		 }
	 },
     {
		xtype : 'grid',
		reference : 'possibleEorEmployeeMatchGrid',
		flex : 1,
		autoScroll : true,
		title : 'Possible EorEmployee matches',
		dockedItems: [{
	        xtype: 'toolbar',
	        dock: 'top',        
	        padding: 5,        
	        items: [
			{
				xtype : 'hiddenfield',
				fieldLabel : 'Timecard Header Id',
				name : 'timecardHeaderId',
				reference : 'tfTimecardHeaderId'
			}, {
				xtype : 'hiddenfield',
				fieldLabel : 'ProjectEmployeeId',
				name : 'projectEmployeeId',
				reference : 'tfProjectEmployeeId'
			}, {
				xtype : 'hiddenfield',
				fieldLabel : 'ClientEmployeeId',
				name : 'clientEmployeeId',
				reference : 'tfClientEmployeeId'
			}, {
				xtype : 'hiddenfield',
				fieldLabel : 'oldEorEmployeeId',
				name : 'oldEorEmployeeId',
				reference : 'tfOldEorEmployeeId'
			}, {
				xtype : 'hiddenfield',
				fieldLabel : 'clientId',
				name : 'clientId',
				reference : 'tfClientId'
			}, {
				xtype : 'hiddenfield',
				fieldLabel : 'BatchId',
				name : 'batchId',
				reference : 'tfBatchId'
			}, {
				xtype : 'checkbox',
				width : 18,
				name : 'eorEmployeeMatch',
				reference : 'cbFirstName'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'First Name',
				labelSeparator : '',
				labelWidth : 70,
				width : '25%',
				maxWidth : 180,
				reference : 'tfFirstName'
			}, {
				xtype : 'tbseparator'
			}, {
				xtype : 'checkbox',
				width : 18,
				name : 'eorEmployeeMatch',
				reference : 'cbLastName'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'Last Name',
				labelSeparator : '',
				labelWidth : 70,
				width : '25%',
				maxWidth : 180,
				reference : 'tfLastName'
			}, {
				xtype : 'tbseparator'
			}, {
				xtype : 'checkbox',
				width : 18,
				name : 'eorEmployeeMatch',
				reference : 'cbSsn'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'SSN',
				labelSeparator : '',
				labelWidth : 30,
				width : '22%',
				maxWidth : 180,
				reference : 'tfSsn'
			},{
				xtype : 'tbseparator'
			}, {
				xtype : 'checkbox',
				width : 18,
				name : 'eorEmployeeMatch',
				reference : 'cbAlternateEmployeeId'
			},
			{
				xtype : 'customtextfield',
				fieldLabel : 'Alternate ID',
				labelSeparator : '',
				labelWidth : 70,
				width : '25%',
				maxWidth : 180,
				reference : 'tfAlternateEmployeeId'
			},{
				xtype : 'tbseparator'
			}, {
				xtype : 'button',
				text : 'Refresh',
				reference : 'refreshBtn',
				iconCls : 'refresh-icon',
				handler : 'onEorEmployeeRefreshBtnClick'
			}]
		}],		
		columns : [{
			xtype : 'rownumberer',
			width : 40,
			resizable : true
		}, {
			text : 'Last Name',
			dataIndex : 'lastName',
			minWidth : 150,
			flex : 1
		}, {
			text : 'First Name',
			dataIndex : 'firstName',
			flex : 1,
			minWidth : 150
		}, {
			text : 'Middle Initial',
			dataIndex : 'middleInitial',
			minWidth : 100
		}, {
			text : 'Employee Type',
			dataIndex : 'employeeType',
			minWidth : 120,
			reference : 'employeeTypeRef',
			hidden : true
		}, {
			text : 'SSN',
			dataIndex : 'ssn',
			flex : 1,
			minWidth : 150
		}, {
			text : 'Alternate ID',
			dataIndex : 'alternateEmployeeId',
			flex : 1,
			minWidth : 150,
			renderer: function(value) {
				return (value == 0 || value == null) ? '' : value;
			}
		   }
		],
		bind : {
			store : '{possibleEorEmployeeMatchList}'
		},
		listeners : {
			itemclick : 'onPossibleEorEmployeeSelection'
		}
	}, {
		xtype : 'form',
		title : 'EorEmployee Detail',
		layout : 'column',
		reference : 'eorEmployeeDetail',
		buttonAlign : 'center',
		bodyPadding : 5,
		buttons : [{
			text : 'Match',
			disabled : true,
			reference : 'eorEmployeeMatchBtn',
			handler : 'onEorEmployeeMatchBtnClick'
		}],
		items : [{
			columnWidth : 0.3,
			xtype : 'container',
			defaults : {
				labelSeparator : ''
			},
			items : [{
				xtype : 'displayfield',
				reference : 'eorEmployeeId',
				name : 'eorEmployeeId'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'SSN',
				reference : 'dfSSN',
				name : 'ssn'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Last Name',
				name : 'lastName'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Address',
				name : 'fullAddress'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'City',
				name : 'city'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Birth Date',
				name : 'birthDate'
			}]
		}, {
			columnWidth : 0.35,
			xtype : 'container',
			defaults : {
				labelSeparator : ''
			},
			items : [{
				xtype : 'displayfield',
				fieldLabel : 'Employee Type',
				name : 'employeeType'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'First Name',
				name : 'firstName'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Alternate ID',
				name : 'alternateEmployeeId',
				renderer: function(value) {
					return (value == 0 || value == null) ? '' : value;
				}
			}, {
				xtype : 'displayfield',
				fieldLabel : 'State',
				name : 'state'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Email',
				name : 'email'
			}]
		}, {
			columnWidth : 0.3,
			xtype : 'container',
			defaults : {
				labelSeparator : ''
			},
			items : [{
				xtype : 'displayfield',
				fieldLabel : 'Pay Frequency',
				name : 'payFrequency'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Middle Initial',
				name : 'middleInitial'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'None',
				style : 'visibility:hidden',
				name : 'None'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Zip',
				name : 'zip'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Phone',
				name : 'phone'
			}

			]
		}]
	}],
	
	listeners: {
		render: 'initEorEmployeeMatchWindow'
	}
});