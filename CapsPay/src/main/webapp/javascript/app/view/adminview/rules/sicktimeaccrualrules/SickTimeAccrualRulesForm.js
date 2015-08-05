/**
 * Admin's rules - Sick Time Accrual Rules form
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.sicktimeaccrualrules.SickTimeAccrualRulesForm',
		{
			extend : 'CapsPay.view.common.CustomForm',
			requires : [ 'CapsPay.view.common.CustomForm' ],
			xtype : 'rules-sicktimeaccrualrulesform',
			bodyPadding : '10 10 20 10',
			isDuplicateBtn : true,
			autoScroll : true,
			defaults : {
				xtype : 'customtextfield',
				layout : 'anchor'// ,
			// labelWidth : 150
			},
			items : [
			/* hidden field is used to save the form */
			{
				xtype : 'customtextfield',
				fieldLabel : 'Id FringeRule',
				hidden : true,
				name : 'id',
				anchor : '70%'
			},
			// {
			// xtype : 'customtextfield',
			// fieldLabel : 'UpdateCount',
			// hidden : true,
			// name : 'updateCount',
			// anchor : '70%'
			// },

			/* eof the hidden field */
			{
				xtype : 'fieldcontainer',
				anchor : '100%',
				layout : 'hbox',
				margin : '0 0 0 10',
				items : [ {
					xtype : 'fieldcontainer',
					anchor : '100%',
					layout : 'vbox',
					items : [ {
						xtype : 'customtextfield',
						fieldLabel : 'Rule Name',
						labelWidth : 130,
						anchor : '45%',
						maxWidth : 600,
						allowBlank : false,
						maxLength : 45,
						name : 'ruleName'
					}, {
						xtype : 'combo',
						fieldLabel : 'State',
						labelWidth : 130,
						anchor : '35%',
						maxWidth : 250,
						name : 'state',
						bind : {
							store : '{stateList}'
						},
						listConfig : {
							minWidth : 200
						},
						valueField : 'state',
						displayField : 'name',
						queryMode : 'local'
					} ]
				}, {
					xtype : 'fieldcontainer',
					anchor : '100%',
					layout : 'vbox',
					// margin : '10 0 0 10',
					items : [ {
						xtype : 'checkbox',
						fieldLabel : 'Active',
						inputValue : 1,
						uncheckedValue : 0,
						margin : '0 0 0 10px',
						name : 'isActive'
					}, {
						xtype : 'customtextfield',
						fieldLabel : 'City',
						anchor : '35%',
						maxWidth : 300,
						maxLength : 60,
						margin : '0 0 0 10px',
						name : 'city'
					} ]
				} ]
			}, {
				xtype : 'box',
				hidden : false,
				autoEl : {
					tag : 'hr'
				}
			}, {
				xtype : 'datefield',
				fieldLabel : 'Effective Date',
				labelWidth : 130,
				margin : '0 0 0 10',
				width : '35%',
				maxWidth : 250,
				value : new Date(),
				format : Helper.getDefaultDateFormat(),
				name : 'effectiveDate'
			}, {
				xtype : 'fieldcontainer',
				anchor : '100%',
				layout : 'hbox',
				margin : '10 0 0 10',
				items : [ {
					xtype : 'customtextfield',
					fieldLabel : 'Min Work Hours',
					width : '35%',
					labelWidth : 130,
					maxWidth : 250,
					name : ''
				}, {
					xtype : 'customtextfield',
					fieldLabel : 'Min Work Days',
					width : '35%',
					maxWidth : 250,
					labelWidth : 130,
					margin : '0 0 0 10px',
					name : ''
				}, {
					xtype : 'customtextfield',
					fieldLabel : 'Min Weekly Work Hours',
					width : '35%',
					maxWidth : 250,
					labelWidth : 150,
					margin : '0 0 0 10px',
					name : ''
				} ]
			}, {
				xtype : 'fieldcontainer',
				anchor : '100%',
				layout : 'hbox',
				margin : '10 0 0 10',
				items : [ {
					xtype : 'customtextfield',
					fieldLabel : 'Min Employee Count',
					width : '35%',
					labelWidth : 130,
					maxWidth : 250,
					name : ''
				}, {
					xtype : 'customtextfield',
					fieldLabel : 'Max Employee Count',
					width : '35%',
					maxWidth : 250,
					labelWidth : 130,
					margin : '0 0 0 10px',
					name : ''
				}, {
					xtype : 'customtextfield',
					fieldLabel : 'Wait Period',
					width : '35%',
					maxWidth : 250,
					labelWidth : 150,
					margin : '0 0 0 10px',
					name : ''
				} ]
			}, {
				xtype : 'fieldcontainer',
				anchor : '100%',
				layout : 'hbox',
				margin : '10 0 0 10',
				items : [ {
					xtype : 'customtextfield',
					fieldLabel : 'Accrual Rate',
					width : '35%',
					labelWidth : 130,
					maxWidth : 250,
					name : ''
				}, {
					xtype : 'customtextfield',
					fieldLabel : 'Min Accrual Hours',
					width : '35%',
					maxWidth : 250,
					labelWidth : 130,
					margin : '0 0 0 10px',
					name : ''
				}, {
					xtype : 'customtextfield',
					fieldLabel : 'Max Accrual Per Year',
					width : '35%',
					maxWidth : 250,
					labelWidth : 150,
					margin : '0 0 0 10px',
					name : ''
				} ]
			}, {
				xtype : 'fieldcontainer',
				anchor : '100%',
				layout : 'hbox',
				margin : '10 0 0 10',
				items : [ {
					xtype : 'checkbox',
					fieldLabel : 'Balance Carry Over',
					inputValue : 1,
					uncheckedValue : 0,
					width : '35%',
					labelWidth : 130,
					maxWidth : 250,
					name : ''
				}, {
					xtype : 'checkbox',
					fieldLabel : 'Payout',
					inputValue : 1,
					uncheckedValue : 0,
					width : '35%',
					maxWidth : 250,
					labelWidth : 130,
					margin : '0 0 0 10px',
					name : ''
				} ]
			}, {
				xtype : 'fieldcontainer',
				anchor : '100%',
				layout : 'hbox',
				margin : '10 0 0 10',
				items : [ {
					xtype : 'checkbox',
					fieldLabel : 'Carry On Rehire',
					inputValue : 1,
					uncheckedValue : 0,
					width : '35%',
					labelWidth : 130,
					maxWidth : 250,
					name : ''
				}, {
					xtype : 'customtextfield',
					fieldLabel : 'Rehired Months',
					width : '35%',
					maxWidth : 250,
					labelWidth : 130,
					margin : '0 0 0 10px',
					name : ''
				} ]
			},

			{
				xtype : 'container',
				layout : 'hbox',
				padding : '5 5 0 10',
				// anchor : '80%',
				items : [ {
					xtype : 'displayfield',
					fieldLabel : 'Last updated By'
				}, {
					xtype : 'tbspacer',
					width : 5
				}, {
					xtype : 'displayfield',
					name : 'updateUser'
				}, {
					xtype : 'tbspacer',
					width : 50
				}, {
					xtype : 'label',
					text : ' @ '
				}, {
					xtype : 'tbspacer',
					width : 5
				}, {
					xtype : 'displayfield',
					fieldLabel : '',
					name : 'updateDatetime'
				} ]
			} ]
		});