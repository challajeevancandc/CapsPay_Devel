Ext.define('CapsPay.view.common.NotesChatPanel', {
    extend: 'Ext.panel.Panel',
    xtype: 'noteschatpanel',

    layout: 'fit',
    title: 'Notes',
    height: 300,
    bodyPadding: 5,
    referenceHolder: true,
    items: [{
        xtype: 'dataview',
        reference: 'chatView',
        itemTpl: [
            '<div style="margin-bottom:10px;">',
            '<div><b>{userId}</b> <span style="font-size:10px;color:#888;">{updateDatetime}</span></div>',
            '<div style="background:#e8e8e8;padding:6px;border-radius:5px;">{note}</div>',
            '</div>'
        ].join(''),
        scrollable: true,
        store: {
            type: 'notesstore'  // External store definition
        }
    }],

    getStore: function() {
        return this.lookupReference('chatView').getStore();
    },

    bbar: [
        {
            xtype: 'textareafield',
            reference: 'chatInput',
            flex: 1,
            height: 35,
            grow: true,
            maxRows: 2,
            emptyText: 'Type your message and press Enter...',
            enableKeyEvents: true,
            listeners: {
                specialkey: function(field, e) {
                    if (e.getKey() === e.ENTER && !e.shiftKey) {
                        e.stopEvent();
                        field.up('noteschatpanel').sendMessage();
                    }
                }
            }
        },
        {
            xtype: 'button',
            text: 'Send',
            handler: function(btn) {
                btn.up('noteschatpanel').sendMessage();
            }
        }
    ],

    sendMessage: function () {
        var input = this.lookupReference('chatInput');
        var message = input.getValue().trim();
        if (!message) {
            return;
        }

        var now = new Date();
        var store = this.lookupReference('chatView').getStore();
        store.add({
            textId: null,
            parentTable: 'TCH',
            parentKey: null,
            updateDatetime: Ext.Date.format(now, 'Y-m-d H:i:s'),
            note: Ext.String.htmlEncode(message),
            isShowOnInvoice: 0,
            deleted: 0,
            updateCount: 0,
            updateUser: Helper.getLoginUserId(),
            userId: Helper.getLoginData().userId
        });

        input.setValue('');

        var me = this;
        Ext.defer(function () {
            var scrollable = me.lookupReference('chatView').getScrollable();
            if (scrollable) {
                scrollable.scrollTo(null, 99999);
            }
        }, 100);
    },

    getMessages: function () {
        var store = this.lookupReference('chatView').getStore();
        return store.getData().items.map(function (record) {
            return {
                textId: record.get('textId') || null,
                parentTable: 'TCH',
                parentKey: record.get('parentKey'),
                updateDatetime: record.get('updateDatetime'),
                note: record.get('note'),
                isShowOnInvoice: 0,
                deleted: 0,
                updateCount: record.get('updateCount') || 0,
                updateUser: record.get('updateUser') || Helper.getLoginUserId(),
                userId: record.get('userId') || Helper.getLoginData().userId
            };
        });
    }
});