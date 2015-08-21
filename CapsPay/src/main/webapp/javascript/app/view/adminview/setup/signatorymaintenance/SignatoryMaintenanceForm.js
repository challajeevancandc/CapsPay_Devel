/**
 * This is SignatoryMaintenance form
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.setup.signatorymaintenance.SignatoryMaintenanceForm',
{
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm',
			'CapsPay.view.common.CustomCombo' ],
	xtype : 'setup-signatorymaintenanceform',
	isDuplicateBtn : false,
	autoScroll : true,
	bodyPadding : 10,
	layout : {
		type : 'anchor',
		align : 'stretch',
		pack : 'start'
	},
	fieldDefaults :{
		labelWidth : 100,
		labelSeparator : ''
	},
	defaults : {
		xtype : 'customtextfield',
		anchor : '100%',
		maxWidth : 700		
	},
	items : [
	/* hidden field is used to save/update/delete the form */
	{
		fieldLabel : 'idsignatoryMaintenance',
		anchor : '30%',
		maxLength : 15,
		hidden : true,
		name : 'id'
	}, {
		fieldLabel : 'UpdateCount',
		hidden : true,
		name : 'updateCount'
	},
	/* end hidden field */
	{
		fieldLabel : 'Signatory #',
		maxWidth : 250,
		allowBlank : false,
		name : 'signatoryNumber'
	}, {
		fieldLabel : 'Name',
		maxWidth : 350,
		allowBlank : false,
		name : 'signatoryName'
	}, {
		fieldLabel : 'Address',
		maxWidth : 350,
		name : 'address1'
	},{
		fieldLabel : '',
		margin : '0 0 5 105',
		maxWidth : 245,
		name : 'address2'
	}, /*{
		xtype : 'fieldcontainer',
		layout : {
			type : 'hbox',
			// align: 'stretchmax',
			pack : 'start'
		},
		defaults : {
			xtype : 'customtextfield',
			
		},
		items : [ {
			xtype : 'displayfield',
//			labelWidth : 100,
			fieldLabel : ''
		}, {
			xtype : 'tbspacer',
			width : 105
		}, {
			fieldLabel : '',
			maxWidth : 450,
			name : 'address2'
		} ]
	}*/ {
		xtype : 'fieldcontainer',
		layout : {
			type : 'hbox',
			align : 'stretchmax',
			pack : 'start'
		},
		defaults : {
			xtype : 'customtextfield',

		},
		items : [ {
			fieldLabel : 'City',
			maxWidth : 250,
			labelWidth : 100,
			name : 'city'
		}, {
			fieldLabel : 'State',
			maxWidth : 120,
			labelWidth : 50,
			margin : '0 0 0 10',
			name : 'state'
		}, {
			xtype : 'numberfield',
			fieldLabel : 'Zip',
			maxWidth : 130,
			labelWidth : 40,
			margin : '0 0 0 10',
			allowBlank : false,
			minLength : 5,
			maxLength : 8,
			hideTrigger : true,
			keyNavEnabled : false,
			mouseWheelEnabled : false,
			name : 'zip'
		} ]
	}, {
		fieldLabel : 'Country',
		maxWidth : 250,
		name : 'country'
	}, {
		xtype : 'fieldcontainer',
		layout : {
			type : 'hbox',
			align : 'stretchmax',
			pack : 'start'
		},
		defaults : {
			xtype : 'customtextfield',

		},
		items : [ {
			xtype : 'numberfield',
			fieldLabel : 'Phone',
			maxWidth : 210,
			labelWidth : 100,
			hideTrigger : true,
			keyNavEnabled : false,
			mouseWheelEnabled : false,
			name : 'phone1'
		}, {
			xtype : 'numberfield',
			fieldLabel : 'Phone 2',
			maxWidth : 160,
			margin : '0 0 0 10',
			labelWidth : 60,
			hideTrigger : true,
			keyNavEnabled : false,
			mouseWheelEnabled : false,
			name : 'phone2'
		}, {
			xtype : 'numberfield',
			fieldLabel : 'Fax',
			maxWidth : 120,
			labelWidth : 40,
			margin : '0 0 0 10',
			hideTrigger : true,
			keyNavEnabled : false,
			mouseWheelEnabled : false,
			name : 'fax'
		} ]
	}, {
		fieldLabel : 'E-mail',
		maxWidth : 300,
		vtype : 'email',
		name : 'email'
	}, {
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		items : [ {
			xtype : 'displayfield',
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
	} ]
});