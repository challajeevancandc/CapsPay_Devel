/**
 * Client - Client Prod Job Number form view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientprodjobnumber.ClientProdJobNumberForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : ['CapsPay.view.common.CustomForm'],
	xtype : 'client-clientprodjobnumberform',
	bodyPadding : '5 10 5 10',
	autoScroll : true,
	layout : {
		type : 'anchor',
		align : 'stretch',
		pack : 'start'
	},
	fieldDefaults : {
		labelWidth : 120,
		anchor : '100%',
		labelSeparator : ''
	},
	defaults : {

		maxWidth : 700
	},
	items : [
	/* hidden field is used to save the form */
	{
		xtype : 'customtextfield',
		fieldLabel : 'Client Production Job Number Id',
		hidden : true,
		name : 'clientProductionJobNumberId'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'UpdateCount',
		hidden : true,
		name : 'updateCount'
	},
	/* eof the hidden field */
	{
		xtype : 'customtextfield',
		fieldLabel : 'Prod Job Num',
		maxWidth : 250,
		maxLength : '15',
		allowBlank : false,
		reference : 'txtProductionJobNumber',
		name : 'productionJobNumber'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'Description',
		maxWidth : 500,
		maxLength : '60',
		allowBlank : false,
		name : 'productionJobNumberDescription'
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