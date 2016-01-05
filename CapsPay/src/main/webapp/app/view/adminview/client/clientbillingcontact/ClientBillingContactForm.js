/**
 * Client - Client Billing Contact form view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientbillingcontact.ClientBillingContactForm',
		{
			extend : 'CapsPay.view.common.CustomForm',
			requires : [ 'CapsPay.view.common.CustomForm' ],
			xtype : 'client-clientbillingcontactform',
			bodyPadding : '5 10 5 10',
			autoScroll : true,
			layout : {
				type : 'anchor',
				align : 'stretch',
				pack : 'start'
			},
			fieldDefaults :{
				labelSeparator : ''
			},
			defaults : {
				labelWidth : 100,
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
				allowBlank:false,
				name : 'contactFirst',
				maxLength : 30
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'Contact Last',
				maxWidth : 400,
				allowBlank:false,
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
				value:'Main',
				reference : 'addressTypeCmb',
				name : 'addressType'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'Address 1',
				maxWidth : 400,
				allowBlank:false,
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
				allowBlank:false,
				maxLength : 30
			}, {
				xtype : 'container',
				margin : '0 0 5 0',
				layout : 'hbox',
				items : [ {
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'State',
					bind : {
						store : '{stateComboList}'
					},
					listConfig : {
						minWidth : 200
					},
					maxWidth : 160,
					width : '50%',
					forceSelection : true,
					valueField : 'state',
					displayField : 'name',
					queryMode : 'local',
					reference : 'stateCombo',
					tpl: Ext.create('Ext.XTemplate',
			                  '<tpl for=".">',
			                   '<div class="x-boundlist-item">',
			                     '{state} - {name}',
			                   '</div>',
			                  '</tpl>'
					),
					name : 'state'
				}, {
					xtype : 'numberfield',
					fieldLabel : 'Zip',
					margin : '0 0 0 20',
					maxWidth : 120,
					labelWidth : 40,
					minValue: 0, //prevents negative numbers
				    // Remove spinner buttons, and arrow key and mouse wheel listeners
				    hideTrigger: true,
				    keyNavEnabled: false,
				    mouseWheelEnabled: false,
					name : 'zip',
					reference : 'txtZip',
					width : '20%',
					minLength :5,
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
					//forceSelection : true,
					valueField : 'iso',
					displayField : 'name',
					value : Helper.getDefaultCountry(),
					queryMode : 'local',
					reference : 'countryCombo',
					name : 'country',
					listeners : {
						select : 'onCountrySelect'
					}
				} ]
			}, {
				xtype : 'numberfield',
				fieldLabel : 'Phone 1',
				maxWidth : 300,
				name : 'phone1',
				maxLength : 20,
				minValue: 0,
				hideTrigger: true,
				keyNavEnabled: false,
				mouseWheelEnabled: false
			}, {
				xtype : 'numberfield',
				fieldLabel : 'Phone 2',
				maxWidth : 300,
				name : 'phone2',
				maxLength : 20,
				minValue: 0,
				hideTrigger: true,
				keyNavEnabled: false,
				mouseWheelEnabled: false
			}, {
				xtype : 'numberfield',
				fieldLabel : 'Fax',
				maxWidth : 300,
				name : 'fax',
				maxLength : 20,
				minValue: 0,
				hideTrigger: true,
				keyNavEnabled: false,
				mouseWheelEnabled: false
			}, {
				xtype : 'textfield',
				fieldLabel : 'Email',
				maxWidth : 500,
				name : 'email',
				vtype:'email',
				maxLength : 90
			},{
				xtype : 'textfield',
				fieldLabel : 'Production Company',
				maxWidth : 400,
				name : 'productionCompany',
				maxLength : 90
			}, {
				xtype : 'container',
				layout : 'hbox',
				padding : '5 5 0 0',
				items : [ {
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
				} ]
			} ]

		});