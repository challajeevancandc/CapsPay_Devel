Ext.define('CapsPay.view.client.clients.ClientsForm', {
	extend : 'CapsPay.view.common.CustomForm',
	//extend:'Ext.form.Panel',
	requires : [ 'CapsPay.view.common.CustomForm',
			'CapsPay.view.common.CustomCombo' ],
	xtype : 'clientsform',
	bodyPadding : '20 0 20 0',
//	autoScroll : true,
//	layout: 'fit',
	layout : {
		type : 'vbox',
		align : 'stretch',
		pack : 'start'
	},

	item:[{
        xtype: 'container',
        layout: 'hbox',
        items:[{
            xtype: 'container',
//            flex: 1,
            layout: 'column',
            items: [
            
            {
                xtype:'customtextfield',
                fieldLabel: 'First Name',
                name: 'firstname',
//                anchor:'30%'
            }, 
        
            ]
        },
     ],
        }]
});