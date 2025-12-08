Ext.define('CapsPay.view.common.noteschatpanel.NotesChatPanel', {
    extend: 'Ext.panel.Panel',
    xtype: 'noteschatpanel',

    requires: [
        'CapsPay.view.common.noteschatpanel.NotesChatPanelController',
        'CapsPay.store.NotesStore'
    ],

    controller: 'noteschatpanel',
    //title: 'Notes',
    layout: {
        type: 'vbox',
        align: 'stretch'
    },
    height: 300,
    bodyPadding: 0,
    referenceHolder: true,

    setParentKey: function (key) {
        this.parentKey = key;
    },

    items: [
        {
            xtype: 'dataview',
            reference: 'chatView',
            flex: 1,
            itemTpl: [
                '<div style="margin-bottom:10px;">',
                '<div><b style="font-size:12px;color:#007bff;">{userId}</b></div>',
                '<div style="background:#e6f0ff;padding:6px 10px;border-radius:8px;max-width:90%;display:inline-block;">',
                '{updateDatetime} - {note}',
                '</div>',
                '</div>'
            ],
            scrollable: 'vertical',
            store: {
                type: 'notesstore'
            },
            padding: '5 10 5 10'
        }
        // {
        //     xtype: 'container',
        //     layout: {
        //         type: 'hbox',
        //         align: 'stretch'
        //     },
        //     padding: '5 5 5 5',
        //     height: 60,
        //     items: [
        //         {
        //             xtype: 'textareafield',
        //             reference: 'chatInput',
        //             flex: 1,
        //             grow: true,
        //             scrollable: 'y',
        //             maxHeight: 100,
        //             height: 35,
        //             maxRows: 2,
        //             emptyText: 'Type your message...',
        //             enableKeyEvents: true,
        //             listeners: {
        //                 specialkey: 'onSpecialKey'
        //             },
        //             style: {
        //                 overflow: 'auto',
        //                 resize: 'none'
        //             }
        //         },
        //         {
        //             xtype: 'container',
        //             layout: {
        //                 type: 'vbox',
        //                 pack: 'end',
        //                 align: 'middle'
        //             },
        //             width: 28,
        //             margin: '0 0 0 5',
        //             items: [
        //                 {
        //                     xtype: 'button',
        //                     iconCls: 'x-fa fa-paper-plane',
        //                     tooltip: 'Send Message',
        //                     reference: 'sendButton',
        //                     margin: '0 0 5 0',
        //                     handler: 'sendMessage',
        //                     style: {
        //                         backgroundColor: '#2b49b7',
        //                         color: '#fff',
        //                         borderRadius: '4px'
        //                     }
        //                 },
        //                 {
        //                     xtype: 'button',
        //                     iconCls: 'x-fa fa-refresh',
        //                     tooltip: 'Refresh Chat',
        //                     handler: 'onNotesRefreshClick',
        //                     style: {
        //                         backgroundColor: '#148415',
        //                         color: '#fff',
        //                         borderRadius: '4px'
        //                     }
        //                 }
        //             ]
        //         }
        //     ]
        // }
    ]
});