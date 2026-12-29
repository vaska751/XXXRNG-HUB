package xxxrng.vizuals;

import com.mojang.blaze3d.platform.InputConstants;
import java.util.List;
import java.util.Locale;
import net.fabricmc.api.ClientModInitializer;
import net.fabricmc.fabric.api.client.event.lifecycle.v1.ClientTickEvents;
import net.fabricmc.fabric.api.client.item.v1.ItemTooltipCallback;
import net.fabricmc.fabric.api.client.keymapping.v1.KeyMappingHelper;
import net.fabricmc.fabric.api.client.rendering.v1.hud.HudElementRegistry;
import net.fabricmc.fabric.api.client.rendering.v1.hud.VanillaHudElements;
import net.fabricmc.fabric.api.event.player.AttackEntityCallback;
import net.minecraft.client.KeyMapping;
import net.minecraft.client.Minecraft;
import net.minecraft.client.gui.GuiGraphicsExtractor;
import net.minecraft.core.particles.ParticleTypes;
import net.minecraft.core.particles.SimpleParticleType;
import net.minecraft.network.chat.Component;
import net.minecraft.resources.Identifier;
import net.minecraft.world.InteractionResult;
import net.minecraft.world.entity.player.Player;

public final class VizualsClient implements ClientModInitializer {
    static final String ID = "xxxrng-vizuals";
    static final List<SimpleParticleType> PARTICLES =
            List.of(ParticleTypes.END_ROD, ParticleTypes.FLAME, ParticleTypes.HEART, ParticleTypes.ENCHANT);
    static final List<String> PARTICLE_NAMES = List.of("Зірки", "Вогонь", "Серця", "Руни");
    private static final String[] SIDES = {"Пд", "Зх", "Пн", "Сх"};
    private static final long COMBO_MS = 3000;

    static Config config;
    /** End of the event timer in System.currentTimeMillis(); 0 means it is off. */
    static long timerEnd;

    private static int hits;
    private static long lastHit;

    @Override
    public void onInitializeClient() {
        config = Config.load();
        config.particle = Math.floorMod(config.particle, PARTICLES.size());

        KeyMapping.Category category = KeyMapping.Category.register(id("main"));
        KeyMapping menuKey = KeyMappingHelper.registerKeyMapping(new KeyMapping(
                "key.xxxrng-vizuals.menu", InputConstants.Type.KEYBOARD, InputConstants.KEY_K, category));
        KeyMapping markerKey = KeyMappingHelper.registerKeyMapping(new KeyMapping(
                "key.xxxrng-vizuals.marker", InputConstants.Type.KEYBOARD, InputConstants.KEY_B, category));

        ClientTickEvents.END_CLIENT_TICK.register(mc -> {
            while (menuKey.consumeClick()) mc.gui.setScreen(new VizualsScreen());
            while (markerKey.consumeClick()) addMarker(mc);
            tick(mc);
        });

        AttackEntityCallback.EVENT.register((player, level, hand, entity, hit) -> {
            // The integrated server fires this event too, so count the client side only.
            if (level.isClientSide() && !player.isSpectator()) {
                long now = System.currentTimeMillis();
                hits = now - lastHit > COMBO_MS ? 1 : hits + 1;
                lastHit = now;
                if (config.hitEffect) {
                    for (int i = 0; i < 10; i++) {
                        level.addParticle(PARTICLES.get(config.particle),
                                entity.getX(), entity.getY() + entity.getBbHeight() * 0.6, entity.getZ(),
                                spread(), spread(), spread());
                    }
                }
            }
            return InteractionResult.PASS;
        });

        ItemTooltipCallback.EVENT.register((stack, context, flag, lines) -> {
            if (!config.unitPrice || stack.getCount() < 2) return;
            for (Component line : lines) {
                double price = PriceParser.parse(line.getString());
                if (price >= 0) {
                    lines.add(Component.literal(String.format(Locale.ROOT, "За 1 шт.: %,.2f", price / stack.getCount())));
                    return;
                }
            }
        });

        HudElementRegistry.attachElementBefore(VanillaHudElements.CHAT, id("hud"), (graphics, delta) -> drawHud(graphics));
    }

    static Identifier id(String path) {
        return Identifier.fromNamespaceAndPath(ID, path);
    }

    private static double spread() {
        return (Math.random() - 0.5) * 0.3;
    }

    private static void tick(Minecraft mc) {
        if (mc.player == null || mc.level == null) return;
        if (timerEnd != 0 && System.currentTimeMillis() >= timerEnd) {
            timerEnd = 0;
            mc.player.sendSystemMessage(Component.literal("[xxxrng vizuals] Час події настав!"));
        }
        if (!config.trail || mc.isPaused()) return;
        var player = mc.player;
        if (player.getDeltaMovement().horizontalDistanceSqr() > 0.002) {
            mc.level.addParticle(PARTICLES.get(config.particle),
                    player.getX() + spread(), player.getY() + 0.15, player.getZ() + spread(), 0, 0.01, 0);
        }
    }

    static String world(Minecraft mc) {
        var server = mc.getCurrentServer();
        return server == null ? "singleplayer" : server.ip;
    }

    private static boolean isHere(Config.Marker m, Minecraft mc) {
        return m.world().equals(world(mc)) && m.dimension().equals(mc.level.dimension().toString());
    }

    static void addMarker(Minecraft mc) {
        if (mc.player == null || mc.level == null) return;
        long n = config.markers.stream().filter(m -> isHere(m, mc)).count() + 1;
        config.markers.add(new Config.Marker("Мітка " + n, world(mc), mc.level.dimension().toString(),
                mc.player.getX(), mc.player.getZ()));
        config.save();
        mc.player.sendSystemMessage(Component.literal("[xxxrng vizuals] Додано: Мітка " + n));
    }

    static void clearMarkers(Minecraft mc) {
        if (mc.level == null) return;
        config.markers.removeIf(m -> isHere(m, mc));
        config.save();
    }

    private static void drawHud(GuiGraphicsExtractor g) {
        Minecraft mc = Minecraft.getInstance();
        if (mc.player == null || mc.level == null) return;
        long now = System.currentTimeMillis();
        int y = 6;
        if (config.hitCounter && hits > 0 && now - lastHit <= COMBO_MS) {
            g.text(mc.font, "Удари: " + hits, 6, y, 0xFFFFB84D, true);
            y += 12;
        }
        if (timerEnd > now) {
            long s = (timerEnd - now + 999) / 1000;
            g.text(mc.font, String.format(Locale.ROOT, "Подія: %02d:%02d", s / 60, s % 60), 6, y, 0xFF7FE0FF, true);
        }
        if (config.compass) drawCompass(g, mc, mc.player);
    }

    private static void drawCompass(GuiGraphicsExtractor g, Minecraft mc, Player player) {
        int center = g.guiWidth() / 2;
        int top = 22;
        g.fill(center - 92, top, center + 92, top + 13, 0x80101018);
        g.fill(center, top, center + 1, top + 13, 0xFFFFFFFF);
        for (int i = 0; i < 4; i++) {
            float diff = wrap(i * 90 - player.getYRot());
            if (Math.abs(diff) <= 85) g.centeredText(mc.font, SIDES[i], center + (int) diff, top + 3, 0xFFFFFFFF);
        }
        for (Config.Marker m : config.markers) {
            if (!isHere(m, mc)) continue;
            double dx = m.x() - player.getX();
            double dz = m.z() - player.getZ();
            float diff = wrap((float) Math.toDegrees(Math.atan2(-dx, dz)) - player.getYRot());
            if (Math.abs(diff) > 85) continue;
            int x = center + (int) diff;
            g.fill(x - 1, top + 9, x + 2, top + 15, 0xFFFF5577);
            if (Math.abs(diff) < 12) {
                g.centeredText(mc.font, m.name() + " · " + (int) Math.hypot(dx, dz) + " м", center, top + 18, 0xFFFF9FB0);
            }
        }
    }

    private static float wrap(float degrees) {
        float d = degrees % 360;
        if (d >= 180) d -= 360;
        if (d < -180) d += 360;
        return d;
    }
}
