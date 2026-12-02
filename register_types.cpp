#include "register_types.h"

#include "src/eosg_active_session.h"
#include "src/eosg_continuance_token.h"
#include "src/eosg_file_transfer_request.h"
#include "src/eosg_lobby_details.h"
#include "src/eosg_lobby_modification.h"
#include "src/eosg_lobby_search.h"
#include "src/eosg_multiplayer_peer.h"
#include "src/eosg_packet_peer_mediator.h"
#include "src/eosg_presence_modification.h"
#include "src/eosg_session_details.h"
#include "src/eosg_session_modification.h"
#include "src/eosg_session_search.h"
#include "src/eosg_transaction.h"

#include "src/ieos.h"

static IEOS *_ieos;
static EOSGPacketPeerMediator *_mediator;

#ifdef GDEXTENSION
static void _drop_signal_connections(Object *p_object) {
    Array targets;
    {
        TypedArray<Dictionary> signals = p_object->get_signal_list();
        for (int64_t i = 0; i < signals.size(); i++) {
            StringName signal_name = Dictionary(signals[i])["name"];
            TypedArray<Dictionary> connections = p_object->get_signal_connection_list(signal_name);
            for (int64_t j = 0; j < connections.size(); j++) {
                Callable callable = Dictionary(connections[j])["callable"];
                targets.push_back(Variant(callable).call("get_object"));
                p_object->disconnect(signal_name, callable);
            }
        }
    }
    targets.clear();
}
#else
static void _drop_signal_connections(Object *p_object) {
    if (!p_object) {
        return;
    }
    
    List<MethodInfo> signals;
    p_object->get_signal_list(&signals);
    
    for (const MethodInfo &E : signals) {
        StringName signal_name = E.name;
        List<Object::Connection> connections;
        p_object->get_signal_connection_list(signal_name, &connections);
        
        for (const Object::Connection &c : connections) {
            Callable callable = c.callable;
            p_object->disconnect(signal_name, callable);
        }
    }
}
#endif

void initialize_eosg_module(ModuleInitializationLevel p_level) {
    if (p_level != MODULE_INITIALIZATION_LEVEL_SCENE) {
        return;
    }

    ClassDB::register_class<IEOS>();
    _ieos = memnew(IEOS);
#ifdef GDEXTENSION
    Engine::get_singleton()->register_singleton("IEOS", IEOS::get_singleton());
#else
    Engine::get_singleton()->add_singleton(Engine::Singleton("IEOS", IEOS::get_singleton()));
#endif


    ClassDB::register_class<EOSGPacketPeerMediator>();
    _mediator = memnew(EOSGPacketPeerMediator);
#ifdef GDEXTENSION
    Engine::get_singleton()->register_singleton("EOSGPacketPeerMediator", EOSGPacketPeerMediator::get_singleton());
#else
    Engine::get_singleton()->add_singleton(Engine::Singleton("EOSGPacketPeerMediator", EOSGPacketPeerMediator::get_singleton()));
#endif

    ClassDB::register_abstract_class<EOSGFileTransferRequest>();
    ClassDB::register_class<EOSGPlayerDataStorageFileTransferRequest>();
    ClassDB::register_class<EOSGTitleStorageFileTransferRequest>();

    ClassDB::register_class<EOSGActiveSession>();
    ClassDB::register_class<EOSGContinuanceToken>();
    ClassDB::register_class<EOSGLobbyDetails>();
    ClassDB::register_class<EOSGLobbyModification>();
    ClassDB::register_class<EOSGLobbySearch>();
    ClassDB::register_class<EOSGMultiplayerPeer>();
    ClassDB::register_class<EOSGPresenceModification>();
    ClassDB::register_class<EOSGSessionDetails>();
    ClassDB::register_class<EOSGSessionModification>();
    ClassDB::register_class<EOSGSessionSearch>();
    ClassDB::register_class<EOSGTransaction>();
}

void uninitialize_eosg_module(ModuleInitializationLevel p_level) {
    if (p_level != MODULE_INITIALIZATION_LEVEL_SCENE) {
        return;
    }

#ifdef GDEXTENSION
    Engine::get_singleton()->unregister_singleton("EOSGPacketPeerMediator");
    Engine::get_singleton()->unregister_singleton("IEOS");
#else
    Engine::get_singleton()->remove_singleton("EOSGPacketPeerMediator");
    Engine::get_singleton()->remove_singleton("IEOS");
#endif


    _drop_signal_connections(_mediator);
    _drop_signal_connections(_ieos);

    memdelete(_mediator);
    memdelete(_ieos);

    _mediator = nullptr;
    _ieos = nullptr;
}

#ifdef GDEXTENSION
extern "C" {
GDExtensionBool GDE_EXPORT eosg_library_init(GDExtensionInterfaceGetProcAddress p_get_proc_address, const GDExtensionClassLibraryPtr p_library, GDExtensionInitialization *r_initialization) {
    GDExtensionBinding::InitObject init_obj(p_get_proc_address, p_library, r_initialization);

    init_obj.register_initializer(initialize_eosg_module);
    init_obj.register_terminator(uninitialize_eosg_module);
    init_obj.set_minimum_library_initialization_level(MODULE_INITIALIZATION_LEVEL_SCENE);

    return init_obj.init();
}
}
#endif
