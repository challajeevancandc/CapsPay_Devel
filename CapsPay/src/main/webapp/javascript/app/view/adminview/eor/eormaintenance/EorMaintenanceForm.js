/**
 * Eor - Eor maintenance form view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.eor.eormaintenance.EorMaintenanceForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'eor-maintenanceform',
	autoScroll : true,
	bodyPadding : 10,

	layout : {
		type : 'column'
	},
	items : [ {
		// columnWidth : 0.6,
		width : 600,
		xtype : 'form',
		layout : 'anchor',
		border : false,
		defaults : {
			xtype : 'customtextfield',
			labelWidth : 130,
			maxWidth : 500,
			width : '100%'
		},
		items : [
		/*
		 * hidden field is used to save the form details
		 */
		{
			xtype : 'customtextfield',
			hidden : true,
			fieldLabel : 'Ideor',
			name : 'id'
		}, {
			xtype : 'customtextfield',
			hidden : true,
			fieldLabel : 'UpdateCount',
			name : 'updateCount'
		},
		/* end of hidden field */
		{
			xtype : 'fieldcontainer',
			layout : {
				type : 'hbox',
				align : 'stretch',
				pack : 'start'
			},
			defaultType : 'customtextfield',
			items : [ {
				fieldLabel : 'Corp Code',
				name : 'corpCode',
				maxLength : 8,
				labelWidth : 130,
				allowBlank : false,
				flex : 1
			}, {
				fieldLabel : 'MasterTax Code',
				xtype : 'customtextfield',
				name : 'MasterTaxCode',
				margin : '0 0 0 5',
				allowBlank : false,
				maxLength : 8,
				flex : 1
			} ]
		}, {
			fieldLabel : 'Corp Name',
			maxLength : 45,
			allowBlank : false,
			name : 'corpName'
		}, {
			fieldLabel : 'DBA Name',
			maxLength : 45,
			name : 'dbaName'
		}, {
			fieldLabel : 'Fed Id',
			allowBlank : false,
			maxLength : 10,
			name : 'fedId'
		}, {
			fieldLabel : 'Address 1',
			maxLength : 45,
			name : 'address1'
		}, {
			fieldLabel : 'Address 2',
			maxLength : 45,
			name : 'address2'
		}, {
			fieldLabel : 'City',
			maxLength : 45,
			name : 'city'
		}, {
			xtype : 'combo',
			fieldLabel : 'State',
			valueField : 'state',
			displayField : 'name',
			queryMode : 'local',
			bind : {
				store : '{stateList}'
			},
			maxWidth : 400,
			allowBlank : false,
			forceSelection : true,
			name : 'state'
		}, {
			fieldLabel : 'Zip',
			maxLength : 10,
			allowBlank : false,
			name : 'zip'
		}, {
			xtype : 'combo',
			fieldLabel : 'Country',
			valueField : 'iso',
			displayField : 'name',
			queryMode : 'local',
			bind : {
				store : '{countryList}'
			},
			allowBlank : false,
			forceSelection : true,
			name : 'iso'
		}, {
			xtype : 'customnumberfield',
			decimalPrecision : 2,
			minValue : 0,
			fieldLabel : 'Max Pmt Amt',
			allowBlank : false,
			maxLength : 10,
			maxValue : 9999999,
			name : 'maxPmtAmt'
		}, {
			fieldLabel : 'Logo Path',
			maxLength : 200,
			name : 'logoPath'
		}, {
			fieldLabel : 'Export Dir',
			allowBlank : false,
			maxLength : 200,
			name : 'exportDir'
		}, {
			fieldLabel : 'Accountmate Db',
			maxLength : 45,
			name : 'accountmateDb'
		}, {
			fieldLabel : 'Employer Number',
			maxLength : 10,
			name : 'employerNo'
		}, {
			xtype : 'displayfield',
			fieldLabel : 'Last Invoice No.',
			name : 'lastInvoiceNum'
		}, {
			xtype : 'checkboxfield',
			fieldLabel : 'Force SUI on Res',
			inputValue : 1,
			uncheckedValue : 0,
			name : 'forceSUIRes'
		}, {
			xtype : 'checkboxfield',
			fieldLabel : 'Is Active',
			checked : true,
			inputValue : 1,
			uncheckedValue : 0,
			name : 'isActive'
		}, {
			xtype : 'fieldcontainer',
			layout : 'hbox',
			items : [ {
				xtype : 'displayfield',
				fieldLabel : 'Last updated By',
				name : 'updateUser'
			}, {
				xtype : 'tbspacer',
				width : '2%'
			}, {
				xtype : 'label',
				text : ' @ '
			}, {
				xtype : 'tbspacer',
				width : '2%'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Last Invoice No.',
				name : 'updateDatetime'
			} ]
		} ]
	}, {
		columnWidth : 1.0,
		layout : 'vbox',
		border : false,
		bodyPadding : 10,
		// margin:'20 0 20 50',
		height : 100,
		items : [ {
			xtype : 'label',
			text : 'W2 Period Information'
		}, {
			xtype : 'grid',
			autoScroll : true,
			flex : 1,
			border : true,
			reference : 'w2PeriodInformationGrid',
			bind : {
				store : '{w2PeriodInformationList}'
			},
			columns : [ {
				text : 'Year',
				minWidth : 100,
				dataIndex : 'year'
			}, {
				text : 'Status',
				minWidth : 100,
				dataIndex : 'status',
				flex : 1
			} ]
		} ]

	} ]

});