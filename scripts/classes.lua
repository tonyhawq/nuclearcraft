---@alias NeutronOutputFormula fun(slow_flux: number, fast_flux: number, temperature: number, dt: number): number, number
---@alias PowerOutputFormula fun(slow_flux: number, fast_flux: number, temperature: number): number
---@alias EfficiencyFormula fun(slow_flux: number, fast_flux: number, temperature: number): number
---@alias GenericFormula fun(slow_flux: number, fast_flux: number, temperature: number): number

---@class (exact) IdentifiedObject
---@field id int
---@field position Vec2

---@class (exact) ReactorOwnedObject: IdentifiedObject
---@field reactor Reactor?
---@field disable_flasher boolean?
---@field entity LuaEntity
---@field surface LuaSurface
---@field flasher LuaRenderObject?
---@field valid boolean
---@field type string

---@alias dir 1|2|3|4

---@class RenderedHoveredThings
---@field objects LuaRenderObject[]

---@class (exact) FuelCharacteristicPrototype
---@field name string
---@field flux string
---@field power string
---@field efficiency string
---@field generates_power bool
---@field flux_significant_variable "s"|"f"|"t"|1|2|3
---@field power_significant_variable "s"|"f"|"t"|1|2|3
---@field efficiency_significant_variable "s"|"f"|"t"|1|2|3
---@field target_slow_flux string?
---@field target_fast_flux string?
---@field max_slow_flux number
---@field max_fast_flux number
---@field max_efficiency number
---@field max_power number
---@field slow_coeff number
---@field fast_coeff number
---@field self_starting bool
---@field order string
---@field description LocalisedString
---@field mj_per_unit 10
---@field min_burnup_temp number?
---@field max_burnup_temp number?
---@field explorer_settings FuelCharacteristicPrototypeExplorerSettings

---@class (exact) FuelCharacteristicPrototypeExplorerSettings
---@field f_maximum number?
---@field f_default number?
---@field s_maximum number?
---@field s_default number?
---@field t_maximum number?
---@field t_default number?

---@class (exact) FuelCharacteristic
---@field mj_per_unit number
---@field min_burnup_temp number
---@field max_burnup_temp number
---@field flux NeutronOutputFormula
---@field power PowerOutputFormula
---@field efficiency EfficiencyFormula
---@field generates_power bool
---@field target_slow_flux GenericFormula?
---@field target_fast_flux GenericFormula?
---@field max_slow_flux number
---@field max_fast_flux number
---@field max_efficiency number
---@field max_power number
---@field name string
---@field self_starting boolean
---@field flux_significant_variable "s"|"f"|"t"|1|2|3
---@field power_significant_variable "s"|"f"|"t"|1|2|3
---@field efficiency_significant_variable "s"|"f"|"t"|1|2|3
---@field prototype FuelCharacteristicPrototype

---@class (exact) Connector
---@field entity LuaEntity
---@field owner ControlRod|FuelRod|Interface|Source|Reflector|Moderator|ConnectorRod|SteamChannel|ReactorFluidInterface

---@class (exact) Affector
---@field control_rods table<int, ControlRod>
---@field affector FuelRod|Source
---@field moderation number

---@class VariableConverter
---@field conversion number

---@class (exact) Affects
---@field control_rods table<int, ControlRod>
---@field variable_converters table<int, VariableConverter>
---@field affects FuelRod
---@field conversion number

---@class (exact) Fuel
---@field item string
---@field burnt_item string
---@field burnt_item_stack_size int?
---@field character_name string
---@field fuel_remaining number
---@field total_fuel number
---@field buffered int
---@field buffered_out int
---@field spent_fuel boolean?

---@class (exact) BurntFuel
---@field from string[]
---@field item string

---@class (exact) OpenFuelRod
---@field id integer
---@field entity LuaEntity
---@field smoke_source LuaEntity?

---@class (exact) FuelIcon
---@field icon LuaRenderObject
---@field count_icon LuaRenderObject
---@field item string
---@field count number

---@class (exact) Interpolation
---@field old_val number
---@field new_val number
---@field old_tick integer
---@field new_tick integer
---@field cache_time integer
---@field cache_val number

---@class (exact) ConnectorRod: ReactorOwnedObject
---@field connector LuaEntity
---@field reactor Reactor?
---@field heat_pipe LuaEntity
---@field type "connector_rod"

---@class (exact) SoundSpec
---@field path string
---@field duration_ticks number

---@class (exact) PlayingSound
---@field spec SoundSpec
---@field position MapPosition
---@field end_tick number

---@alias FluidCircuitConsumer SteamChannel|FuelRod

---@class (exact) ReactorFluidInterface: ReactorOwnedObject
---@field type "fluid_interface"
---@field fluid_circuit_id string?
---@field linked_channels table<int, FluidCircuitConsumer>
---@field linked_channel_count int
---@field mode "input"|"output"|"none"
---@field connector LuaEntity
---@field circuit_volume number
---@field volume number
---@field special_flasher LuaRenderObject?
---@field fluid_arrow LuaRenderObject?

---@class (exact) SteamChannel: ReactorOwnedObject
---@field type "steam_channel"
---@field cold_flasher LuaRenderObject?
---@field fluid_circuit_id string?
---@field input_parent ReactorFluidInterface?
---@field output_parent ReactorFluidInterface?
---@field connector LuaEntity
---@field conversion number
---@field prototype SteamChannelPrototype
---@field in_volume number
---@field out_volume number
---@field max_conversion number
---@field min_conversion number
---@field special_flasher LuaRenderObject?
---@field circuit_label LuaRenderObject?

---@class (exact) FuelRod: ReactorOwnedObject
---@field special_flasher LuaRenderObject?
---@field input_parent ReactorFluidInterface?
---@field circuit_label LuaRenderObject?
---@field fluid_in_temp number?
---@field fluid_out_temp number?
---@field updated_at integer
---@field extra_ff number?
---@field extra_cf number?
---@field extra_sf number?
---@field fuel_type "item"|"fluid"
---@field fluidbox LuaEntity?
---@field fluid_circuit_id string?
---@field hid int
---@field flux_coeff_modifier number
---@field opening_state number?
---@field opening_pause number?
---@field opened_sprite LuaRenderObject?
---@field paused boolean?
---@field interpolated table<string, Interpolation>
---@field idle_sound PlayingSound
---@field fuel_icon FuelIcon?
---@field has_minable boolean
---@field smoke_source LuaEntity?
---@field force LuaForce
---@field melted_down boolean?
---@field wants_fuel string?
---@field wants_min number
---@field wants_max number
---@field type "fuel"
---@field fuel Fuel?
---@field visualization_mode "none"|"simple"|"complex"
---@field affects Affects[][]
---@field neutron_paths table<dir, NeutronPath>
---@field power number
---@field fast_coeff number
---@field slow_coeff number
---@field fast_flux number
---@field slow_flux number
---@field cslow number
---@field cfast number
---@field in_slow_flux number
---@field in_fast_flux number
---@field base_fast_flux number
---@field base_slow_flux number
---@field entity LuaEntity
---@field connector LuaEntity
---@field reactor Reactor?
---@field temperature number
---@field base_efficiency number
---@field efficiency number
---@field affectable_distance number
---@field interface LuaEntity
---@field csection LuaLogisticSection?
---@field delta_flux number
---@field requested boolean
---@field requested_waste boolean
---@field tsig SignalID
---@field psig SignalID
---@field esig SignalID
---@field fsig SignalID
---@field sfsig SignalID
---@field ffsig SignalID
---@field dfsig SignalID
---@field networked boolean
---@field prototype FuelRodPrototype

---@class (exact) HoverSettings
---@field enable_controlrod bool
---@field enable_reflector bool
---@field enable_interface bool
---@field enable_fuelrod bool
---@field bounces int


---@class (exact) ControlRod: ReactorOwnedObject
---@field type "control"
---@field beep_noise PlayingSound
---@field insertion number
---@field heat_pipe LuaEntity?
---@field entity LuaEntity
---@field connector LuaEntity
---@field reactor Reactor?
---@field useg boolean
---@field flat_absorption number
---@field relative_absorption number
---@field moderation number
---@field prototype ControlRodPrototype
---@field group int?

---@class ModeratorLike
---@field conversion number

---@class (exact) Moderator: ReactorOwnedObject
---@field type "mod"
---@field conversion number
---@field heat_pipe LuaEntity?
---@field connector LuaEntity?
---@field entity LuaEntity
---@field reactor Reactor?

---@class (exact) Source: ReactorOwnedObject
---@field type "source"
---@field connector LuaEntity?
---@field entity LuaEntity
---@field reactor Reactor?
---@field slow_flux number
---@field fast_flux number
---@field penalty number
---@field range number

---@class (exact) Reflector: ReactorOwnedObject
---@field type "reflector"
---@field entity LuaEntity
---@field connector LuaEntity?
---@field reactor Reactor?
---@field heat_pipe LuaEntity?
---@field reflection_distance number
---@field bounce_limit number
---@field angle number?

---@class (exact) ReactorReassemblyFailure
---@field interface Interface

---@class (exact) Interface: ReactorOwnedObject
---@field type "interface"
---@field show_statistics_pane boolean?
---@field autoassemble boolean?
---@field input boolean
---@field update_rate int?
---@field output boolean
---@field entity LuaEntity
---@field connector LuaEntity
---@field reactor Reactor?
---@field output_item string?
---@field group integer?
---@field csection LuaLogisticSection?
---@field controller boolean
---@field gsig SignalID
---@field insertion number

---@class (exact) GroupInsertion
---@field owners table<integer, bool>
---@field val number

---@class (exact) ProviderFuel
---@field from Interface
---@field count number
---@field inventory LuaInventory

---@class (exact) DumpFuel
---@field from Interface
---@field count number
---@field inventory LuaInventory

---@class (exact) NeutronPath.Node
---@field type "control"|"fuel"|"reflector"|"moderator"|"channel"
---@field rod FuelRod|ControlRod|Moderator|Reflector|SteamChannel

---@class (exact) NeutronPath
---@field nodes NeutronPath.Node[]

---@class (exact) NeutronPathState
---@field fast_width number
---@field slow_width number
---@field from Vec2
---@field slow_offset Vec2
---@field fast_offset Vec2
---@field fast_from Vec2?
---@field slow_from Vec2?

---@class (exact) ReactorOpeningState
---@field attempting_action "open"|"close"
---@field min_extraction_percentage number
---@field max_extraction_percetange number

---@class (exact) Reactor
---@field fluid_interfaces table<int, ReactorFluidInterface>
---@field steam_channels table<int, SteamChannel>
---@field next_hid int
---@field opening_state ReactorOpeningState?
---@field fission_paused boolean?
---@field last_tick int
---@field update_rate int
---@field connectors table<int, Connector>
---@field fuel_rods FuelRod[]
---@field control_rods ControlRod[]
---@field moderators Moderator[]
---@field sources Source[]
---@field reflectors Reflector[]
---@field enabled boolean
---@field id int
---@field outputs Interface[]
---@field inputs Interface[]
---@field visualize boolean?
---@field have_spent FuelRod[]
---@field fuels table<string, ProviderFuel>
---@field need_fuel number
---@field need_waste number
---@field dumps table<string, DumpFuel>
---@field insertions table<int, GroupInsertion>
---@field interfaces Interface[]
---@field controllers Interface[]
---@field group_controllers boolean
---@field melting_down boolean?
---@field score number
---@field cscore number
---@field iscore number
---@field add_score number
---@field add_cscore number
---@field add_iscore number
---@field k int?
---@field ck int?
---@field ik int?
---@field surface LuaSurface
---@field position Vec2
---@field queued_spawns table[]
---@field meltdown_source_pos Vec2?
---@field valid boolean
---@field force LuaForce
---@field heatmap ReactorHeatmapVisualization?

---@class (exact) ReactorHeatmapVisualization
---@field mode "heat"|"power"|"ff"|"sf"
---@field min number
---@field max number
---@field rendered table<int, LuaRenderObject>

---@class Debris
---@field sprite SpritePath
---@field rotation number
---@field rotation_speed number
---@field x number
---@field xv number
---@field y number
---@field yv number
---@field z number
---@field zv number
---@field landed_entity string?
---@field force (string|LuaForce)?
---@field render LuaRenderObject
---@field surface LuaSurface
---@field ttl number

---@class (exact) CoolingTower
---@field id number
---@field entity LuaEntity
---@field smoke LuaEntity?

---@class (exact) Spec.FuelRod
---@field name string
---@field slow_cross_section number
---@field fast_cross_section number
---@field affectable_distance number

---@class (exact) Spec.Moderator
---@field name string
---@field conversion number

---@class (exact) Spec.Reflector
---@field reflection_distance number
---@field bounce_limit number
---@field scattering number

---@class (exact) Spec.Source
---@field efficiency_penalty number
---@field slow_flux number
---@field fast_flux number

---@class (exact) TagUtil.RRecord
---@field entity LuaEntity
---@field cached_tags table
---@field get fun(self: TagUtil.RRecord, k: string|number): any

---@class (exact) TagUtil.RWRecord : TagUtil.RRecord
---@field commit fun(self: TagUtil.RWRecord): nil
---@field set fun(self: TagUtil.RWRecord, k: any, v: any): nil
---@field remove fun(self: TagUtil.RWRecord, k:string|number): nil

---@class (exact) TagUtil.RWUnassociated
---@field cached_tags table
---@field get fun(self: TagUtil.RWUnassociated, k: string|number): any
---@field set fun(self: TagUtil.RWUnassociated, k: any, v: any): nil
---@field remove fun(self: TagUtil.RWUnassociated, k:string|number): nil

---@alias Argname "t"|"f"|"s"
---@alias Argnumber 1|2|3

---@class (exact) Vec2
---@field x number
---@field y number

---@class (exact) GraphCreationConfig
---@field name string
---@field argc int
---@field func string
---@field force_regenerate boolean?
---@field width int
---@field height int
---@field x_min int
---@field x_max int
---@field return_labels table<any, LocalisedString>
---@field x_axis LocalisedString?
---@field y_axis LocalisedString?
---@field y_min number?
---@field y_max number?
---@field xscale number?
---@field yscale number?
---@field scale number?
---@field integration_arg Argnumber?

---@class (exact) Graph
---@field name string
---@field args table<any, number>
---@field func string
---@field return_count int
---@field selected_return int
---@field x_scale number
---@field y_scale number
---@field x_axis_name LocalisedString
---@field y_axis_name LocalisedString
---@field integration_arg Argnumber
---@field cursor number?
---@field rendered table<string, LuaRenderObject>
---@field x_min number
---@field x_max number
---@field y_min number?
---@field y_max number?
---@field graph table<any, LuaRenderObject>
---@field line_width number
---@field last_calculated_y_min number?
---@field last_calculated_y_max number?
---@field origin Vec2
---@field base Vec2
---@field height number
---@field width number
---@field surface LuaSurface
---@field return_labels table<any, LocalisedString>
---@field px_width number
---@field px_height number
---@field tags Tags
---@field position Vec2
---@field zoom number

---@alias ArrPos [number, number]
---@alias SimplePos MapPosition|Vec2|ArrPos

---@class (exact) Structure.NamedFieldsEntity
---@field name string
---@field position SimplePos
---@field direction defines.direction?

---@alias Structure.ArrEntity [string, SimplePos, defines.direction?]

---@alias Structure.Entity Structure.NamedFieldsEntity|Structure.ArrEntity

---@class (exact) CameraHelpers
---@field to_relative fun(pos: SimplePos): Vec2
---@field to_relative_center fun(pos: SimplePos): Vec2

---@class (exact) Structure
---@field prefab_name string
---@field entities table<any, Structure.Entity>
---@field on_created fun(entities: LuaEntity[], helpers: CameraHelpers)?

---@class (exact) Camera
---@field entities table<any, LuaEntity>?
---@field entity LuaEntity?
---@field zoom number
---@field position ArrPos

---@class (exact) Graph.rename_graph_axis_cfg
---@field x LocalisedString?
---@field y LocalisedString?
---@field x_axis LocalisedString?
---@field y_axis LocalisedString?

---@alias LumpStoredRod FuelRod|ControlRod|Source
---@alias TaggedROO FuelRod|ControlRod|Interface

---@class (exact) EnableShortcutAction
---@field player_index int
---@field shortcut string
---@field type "enable"

---@class (exact) DisableShortcutAction
---@field player_index int
---@field shortcut string
---@field type "disable"

---@namespace CYR
---@class (exact) Storage 
---@field hovered_things table<int, RenderedHoveredThings>
---@field debug boolean?
---@field reactors table<int, Reactor>
---@field camera_surface LuaSurface?
---@field camera_surface_index int?
---@field connectors table<int, Connector>
---@field interpolation_tick int
---@field cameras_by_entity table<string, Camera>
---@field cameras_by_structure table<string, Camera>
---@field graphs table<string, Graph>
---@field current_camera_x number
---@field current_graph_camera_x number
---@field rods table<int, LumpStoredRod>
---@field interfaces table<int, Interface>
---@field moderators table<int, Moderator>
---@field open_rods table<int, OpenFuelRod>
---@field last_reactor_id integer
---@field coolers table<int, CoolingTower>
---@field coolk int
---@field debris table<int, Debris>
---@field for_next_tick table<int, function>
---@field reflectors table<int, Reflector>
---@field WARN_DOES_ERROR boolean?
---@field shown_warnings_count number?
---@field connector_rods table<int, ConnectorRod>
---@field loaded_fuel_characteristics table<string, FuelCharacteristicPrototype>
---@field ownedobject_by_unit_number table<int, ReactorOwnedObject>
---@field parents_to_kill table<int, LuaEntity>
---@field shortcut_actions table<uint, EnableShortcutAction|DisableShortcutAction>?
---@field steam_channels table<int, SteamChannel>
---@field fluid_interfaces table<int, ReactorFluidInterface>