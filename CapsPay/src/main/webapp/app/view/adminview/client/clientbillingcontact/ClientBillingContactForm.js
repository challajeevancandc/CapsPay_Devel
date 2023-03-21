/**
 * Client - Client Billing Contact form view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientbillingcontact.ClientBillingContactForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : ['CapsPay.view.common.CustomForm'],
	xtype : 'client-clientbillingcontactform',
	bodyPadding : '5 10 5 10',
	autoScroll : true,
	layout : {
		type : 'anchor',
		align : 'stretch',
		pack : 'start'
	},
	fieldDefaults : {
		labelSeparator : ''
	},
	defaults : {
		labelWidth : 120,
		anchor : '100%',
		maxWidth : 700
	},
	items : [
	/* hidden field is used to save the form */
	{
		xtype : 'customtextfield',
		fieldLabel : 'Client Billing Contact Id',
		hidden : true,
		name : 'clientBillingContactId'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'UpdateCount',
		hidden : true,
		name : 'updateCount'
	},
	/* eof the hidden field */
	{
		xtype : 'customtextfield',
		fieldLabel : 'Contact First',
		maxWidth : 400,
		allowBlank : false,
		name : 'contactFirst',
		maxLength : 30
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'Contact Last',
		maxWidth : 400,
		allowBlank : false,
		name : 'contactLast',
		maxLength : 30
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'Contact Title',
		maxWidth : 400,
		name : 'contactTitle',
		maxLength : 30
	}, {
		xtype : 'combo',
		selectOnFocus : true,
		fieldLabel : 'Contact Type',
		hidden : false,
		reference : 'contactTypeCmb',
		bind : {
			store : '{contactTypeList}'
		},
		maxWidth : 300,
		allowBlank : false,
		forceSelection : true,
		valueField : 'addressTypeDescription',
		displayField : 'addressTypeDescription',
		queryMode : 'local',
		value : 'Main',
		reference : 'addressTypeCmb',
		name : 'addressType'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'Billing Client',
		maxWidth : 400,
		name : 'productionCompany',
		reference : 'txtBillingClient',
		maxLength : 100
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'Address 1',
		maxWidth : 400,
		allowBlank : false,
		name : 'address1',
		maxLength : 40
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'Address 2',
		maxWidth : 400,
		name : 'address2',
		maxLength : 40
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'City',
		maxWidth : 300,
		name : 'city',
		allowBlank : false,
		maxLength : 30
	}, {
		xtype : 'container',
		margin : '0 0 5 0',
		layout : 'hbox',
		items : [{
			xtype : 'combo',
			labelWidth : 120,
			selectOnFocus : true,
			fieldLabel : 'State',
			bind : {
				store : '{stateComboList}'
			},
			listConfig : {
				minWidth : 200
			},
			maxWidth : 180,
			width : '50%',
			valueField : 'state',
			displayField : 'state',
			queryMode : 'local',
			reference : 'stateCombo',
			tpl : Ext.create('Ext.XTemplate', '<tpl for=".">', '<div class="x-boundlist-item">', '{state} - {name}', '</div>', '</tpl>'),
			name : 'state'
		}, {
			xtype : 'customtextfield',
			fieldLabel : 'Zip',
			margin : '0 0 0 20',
			maxWidth : 100,
			labelWidth : 30,
			minValue : 0,
			/*
			 * hideTrigger: true, keyNavEnabled: false, mouseWheelEnabled: false,
			 */
			name : 'zip',
			reference : 'txtZip',
			width : '20%',
			// minLength :5,
			maxLength : 10
		}, {
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Country',
			bind : {
				store : '{countryList}'
			},
			listConfig : {
				minWidth : 300
			},
			maxWidth : 250,
			labelWidth : 50,
			width : '30%',
			margin : '0 0 0 20',
			allowBlank : false,
			forceSelection : true,
			valueField : 'iso',
			displayField : 'name',
			value : 'US',
			queryMode : 'local',
			reference : 'countryCombo',
			name : 'country',
			listeners : {
				select : 'onCountrySelect'
			}
		}]
	}, {
		xtype : 'textfield',
		fieldLabel : 'Phone 1',
		maskType : 'phone',
		maskRe : /[+0-9]/,
		maxWidth : 300,
		name : 'phone1',
		maxLength : 20
	}, {
		xtype : 'textfield',
		fieldLabel : 'Phone 2',
		maxWidth : 300,
		name : 'phone2',
		maxLength : 20,
		maskType : 'phone',
		maskRe : /[+0-9]/
	}, {
		xtype : 'textfield',
		fieldLabel : 'Fax',
		maxWidth : 300,
		name : 'fax',		
		maxLength : 20,
		maskType : 'phone',
		maskRe : /[+0-9]/
	}, {
		xtype : 'textfield',
		fieldLabel : 'Email',
		maxWidth : 515,
		name : 'email',
		vtype : 'multipleMails',
		maxLength : 1000
	}, {
		xtype : 'container',
		margin : '0 0 5 0',
		layout : 'hbox',
	    defaults : {
			inputValue : 1,
			uncheckedValue : 0
		},
		items : [{
		   xtype : 'customtextfield',
		fieldLabel : 'Employer',
		maxWidth : 400,
		name : 'worksiteEmployer',
		reference : 'txtWorksiteEmployer',
		maxLength : 150,
		labelWidth : 121
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Worksite',
			maxWidth : 100,
		    labelWidth : 50,
			width : '50%',
			margin : '0 0 0 25',
			checked : true,
			name : 'isWorksite',
			reference : 'isWorksite'
			
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Staffing',
			maxWidth : 100,
			labelWidth : 50,
			width : '50%',
			margin : '0 0 0 20',
			name : 'isStaffing',
			reference : 'isStaffing'
			
		}]
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'Check Address 1',
		maxWidth : 400,
		name : 'checkAddressLine1',
		maxLength : 90
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'Check Address 2',
		maxWidth : 400,
		name : 'checkAddressLine2',
		maxLength : 90
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'City', // check city
		maxWidth : 400,
		name : 'checkCity',
		maxLength : 90
	}, {
		xtype : 'container',
		margin : '0 0 5 0',
		layout : 'hbox',
		items : [{
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'State',
			bind : {
				store : '{stateComboList}'
			},
			listConfig : {
				minWidth : 200
			},
			maxWidth : 180,
			width : '50%',
			labelWidth : 120,
			valueField : 'state',
			displayField : 'state',
			queryMode : 'local',
			reference : 'checkStateCombo',
			tpl : Ext.create('Ext.XTemplate', '<tpl for=".">', '<div class="x-boundlist-item">', '{state} - {name}', '</div>', '</tpl>'),
			name : 'checkState'
		}, {
			xtype : 'customtextfield',
			fieldLabel : 'Zip',
			margin : '0 0 0 20',
			maxWidth : 100,
			labelWidth : 30,
			minValue : 0,
			name : 'checkZip',
			reference : 'txtCheckZip',
			width : '20%',
			// minLength :5,
			maxLength : 10
		}, {
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Country',
			bind : {
				store : '{countryList}'
			},
			listConfig : {
				minWidth : 300
			},
			maxWidth : 250,
			labelWidth : 50,
			width : '30%',
			margin : '0 0 0 20',
			allowBlank : true,
			forceSelection : true,
			valueField : 'iso',
			displayField : 'name',
			queryMode : 'local',
			reference : 'checkCountryCombo',
			name : 'checkCountry',
			listeners : {
				select : 'onCheckCountrySelect'
			}
		}]
	}, {
		xtype : 'container',
		margin : '0 0 5 0',
		layout : 'hbox',
		defaults : {
			xtype : 'checkbox',
			inputValue : 1,
			uncheckedValue : 0
		},
		items : [{
			fieldLabel : 'CPAS',
			maxWidth : 160,
			labelWidth : 160,
			width : '25%',
			reference : 'isCpas',
			name : 'isCpas'
		}, {
			fieldLabel : 'Lajit',
			margin : '0 0 0 30',
			maxWidth : 160,
			labelWidth : 140,
			name : 'isLajit',
			reference : 'isLajit',
			width : '25%'
		}, {
			fieldLabel : 'CAPSPay',
			maxWidth : 140,
			labelWidth : 120,
			width : '25%',
			margin : '0 0 0 25',
			reference : 'isCapspay',
			name : 'isCapspay'
		}]
	}, {    
		xtype : 'container',
		margin : '0 0 5 0',
		layout : 'hbox',
		defaults : {
			xtype : 'checkbox',
			inputValue : 1,
			uncheckedValue : 0
		},
		items : [ {
			fieldLabel : 'ETC',
			maxWidth : 160,
			labelWidth : 160,
			width : '25%',
			reference : 'isEtc',
			name : 'isEtc'
		}, {   
			fieldLabel : 'Production Incentives',
			maxWidth : 160,
			labelWidth : 140,
			width : '25%',
			margin : '0 0 0 30',
			reference : 'isProductionIncentives',
			name : 'isProductionIncentives'
		},{
			fieldLabel : 'Labor Relations',
			maxWidth : 140,
			labelWidth : 120,
			width : '25%',
			margin : '0 0 0 25',
			reference : 'isLaborRelations',
			name : 'isLaborRelations'
		}]
	}, {
		xtype : 'container',
		margin : '0 0 5 0',
		layout : 'hbox',
		defaults : {
			xtype : 'checkbox',
			inputValue : 1,
			uncheckedValue : 0
		},
		items : [{
			fieldLabel : 'Commercial Freelancers',
			maxWidth : 160,
			labelWidth : 160,
			width : '25%',
			reference : 'isCommercialFreelancers',
			name : 'isCommercialFreelancers'
		}, {
			fieldLabel : 'Executives',
			maxWidth : 160,
			labelWidth : 140,
			width : '25%',
			margin : '0 0 0 30',
			reference : 'isExecutives',
			name : 'isExecutives'
		}, {
			fieldLabel : 'Finance',
			maxWidth : 140,
			labelWidth : 120,
			width : '25%',
			margin : '0 0 0 25',
			reference : 'isFinance',
			name : 'isFinance'
		}]
	}, {
		xtype : 'container',
		margin : '0 0 5 0',
		layout : 'hbox',
		defaults : {
			xtype : 'checkbox',
			inputValue : 1,
			uncheckedValue : 0
		},
		items : [{
			fieldLabel : 'Film Commissioners/Office',
			maxWidth : 160,
			labelWidth : 160,
			width : '25%',
			reference : 'isFilmCommissionersOffice',
			name : 'isFilmCommissionersOffice'
		}, {
			fieldLabel : 'Production Accountants',
			maxWidth : 160,
			labelWidth : 140,
			width : '25%',
			margin : '0 0 0 30',
			reference : 'isProductionAccountants',
			name : 'isProductionAccountants'
		}, {
			fieldLabel : 'Sales',
			maxWidth : 140,
			labelWidth : 120,
			width : '25%',
			margin : '0 0 0 25',
			reference : 'isSales',
			name : 'isSales'
		}]
	}, {
		xtype : 'checkbox',
		inputValue : 1,
		uncheckedValue : 0,
		fieldLabel : 'Receive AR Communications',
		maxWidth : 160,
		labelWidth : 160,
		width : '25%',
		reference : 'isReceiveARCommunications',
		name : 'isReceiveARCommunications'
	}, {
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		items : [{
			xtype : 'displayfield',
			fieldLabel : 'Last updated By'
		}, {
			xtype : 'displayfield',
			name : 'userId'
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
		}]
	}]
});