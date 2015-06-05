Ext.define('CapsPay.view.client.clients.ClientsForm', {
	extend : 'CapsPay.view.common.CommonForm',
	//extend:'Ext.form.Panel',
	requires : [ 'CapsPay.view.common.CommonForm',
			'CapsPay.view.common.CommonCombo' ],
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
                xtype:'textfield',
                fieldLabel: 'First Name',
                name: 'firstname',
//                anchor:'30%'
            }, 
        
            ]
        },
     ],
        }]
});