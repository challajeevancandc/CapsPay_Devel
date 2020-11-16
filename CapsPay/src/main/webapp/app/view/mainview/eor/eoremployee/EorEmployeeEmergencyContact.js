/**
 * Main's eor - Eor Employee -> Emergency Contact view
 * 
 * @author ktonduru
 */

Ext.define('CapsPay.view.mainview.eor.eoremployee.EorEmployeeEmergencyContact',
{
	extend : 'Ext.container.Container',
	requires : [ 'Ext.container.Container', 'Ext.grid.filters.Filters' ],
	xtype : 'eoremployee-emergencycontact',
	// added property to get the grid object and form
	// dynamically
	gridReference : 'eoremployeeemergencycontactGrid',
	formReference : 'eoremployeeemergencycontactForm',
	
	autoScroll : true,
	// End
	layout : {
		type : 'vbox',
		align : 'stretch',
		pack : 'start'
	},
	items : [{
		xtype : 'form',
		border : false,
		reference : 'eorEmployeeEmergencyContactForm',
		bodyPadding : 5,
		margin : '5',
		defaults : {
			labelSeparator : '',
			labelWidth : 120
		},
		layout : {
			type : 'vbox',
			align : 'stretch',
			pack : 'start'
		},
		items : [{
			xtype : 'container',
			layout : {
				type : 'column',
				pack : 'start'
			},
			items : [{
				xtype : 'container',
				layout : 'vbox',
				defaults : {
					labelWidth : 100,
					labelSeparator : ''
				},
				items : [{
					xtype : 'customtextfield',
					fieldLabel : 'eorEmployeeEmergencyContact Id',
					hidden : true,
					name : 'eorEmployeeEmergencyContactId',
					anchor : '70%'
				}, {
					xtype : 'customtextfield',
					fieldLabel : 'UpdateCount',
					hidden : true,
					name : 'updateCount',
					anchor : '70%'
				}, {
					xtype : 'customtextfield',
					fieldLabel : 'Name',
					width : 300,
					maxLength : 30,
					name : 'name',
				   reference : 'emergencyName',
				   tabIndex : 1
				}, {
					xtype : 'customtextfield',
					fieldLabel : 'Address 1',
					width : 300,
					name : 'address1',
					reference : 'emergencyAddress1',
					maxLength : 30,
					tabIndex : 2
				}, {
					xtype : 'customtextfield',
					fieldLabel : 'City',
					width : 300,
					name : 'city',
					reference : 'emergencyCity',
					maxLength : 20,
					tabIndex : 3
				}, {
					xtype : 'customtextfield',
					fieldLabel : 'Zip',
					width : 300,
					name : 'zip',
					reference : 'emergencyZip',
					tabIndex : 4,
					maxLength : 10
				}, {
					xtype : 'textfield',
					fieldLabel : 'Home Phone',
					width : 210,
					maskType : 'phone',
					maskRe : /[+0-9]/,
					name : 'homephone',
					reference : 'emergencyHomephone',
					tabIndex : 5,
					maxLength : 20
				},{
					xtype : 'textfield',
					fieldLabel : 'Mobile Phone',
					width : 210,
					maskType : 'phone',
					maskRe : /[+0-9]/,
					name : 'mobilephone',
					reference : 'emergencyMobilephone',
					tabIndex : 6,
					maxLength : 20
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Update UserId',
					width : 300,
					name : 'userId'
				}]
			}, {
				xtype : 'container',
				layout : 'vbox',
				margin : '0 0 0 10',
				defaults : {
					labelWidth : 90,
					labelSeparator : ''
				},
				items : [{
					xtype : 'displayfield',
					fieldLabel : 'Blank',
					style : 'visibility : hidden'
				}, {
					xtype : 'customtextfield',
					fieldLabel : 'Address 2',
					width : 280,
					name : 'address2',
					reference : 'emergencyAddress2',
					maxLength : 30,
					tabIndex : 2
				}, {
					xtype : 'fieldcontainer',
					layout : 'hbox',
					defaults : {
						labelWidth : 90,
						labelSeparator : ''
					},
					items : [{
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'State',
						valueField : 'state',
						displayField : 'state',
						queryMode : 'local',
						tpl : Ext.create('Ext.XTemplate',
										'<tpl for=".">',
										'<div class="x-boundlist-item">',
										'{state} - {name}',
										'</div>',
										'</tpl>'),
						width : 150,
						maxLength : 2,
						bind : {
							store : '{EmergencyContactstateComboList}'
						},
						listConfig : {
							minWidth : 200
						},
						reference : 'stateEmergencyCombo',
						name : 'state',
						tabIndex : 3,
						listeners : {
							select : 'onEmergencyStateComboSelect'
						}
					},{
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'Country',
						labelWidth : 45,
						valueField : 'iso',
						displayField : 'name',
						queryMode : 'local',
						reference : 'cmbEorEmergencyCountry',
						width : 175,
						margin : '0 0 0 5',
						bind : {
							store : '{countryList}'
						},
						listConfig : {
							minWidth : 200
						},
						listeners : {
							select : 'onEmergencyCountryComboSelect'
						},
						name : 'country',
						tabIndex : 3
					}]
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Blank',
					style : 'visibility : hidden'
				}, {
					xtype : 'textfield',
					fieldLabel : 'Day Phone',
					width : 210,
					maskType : 'phone',
					maskRe : /[+0-9]/,
					name : 'dayphone',
					reference : 'emergencyDayphone',
					tabIndex : 5,
					maxLength : 20
				}, {
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Relationship',
					valueField : 'relationId',
					displayField : 'relationName',
					queryMode : 'local',
					width : 300,
					maxLength : 20,
					bind : {
						store : '{employeeRelationList}'
					},
					name : 'relationship',
					reference : 'emergencyRelationship',
					tabIndex : 6
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Update Date',
					width : 300,
					name : 'updateDatetime'
				}]
			}]
		}]
	}]
});
