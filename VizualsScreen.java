package xxxrng.vizuals;

import java.util.function.BooleanSupplier;
import net.minecraft.client.gui.GuiGraphicsExtractor;
import net.minecraft.client.gui.components.Button;
import net.minecraft.client.gui.screens.Screen;
import net.minecraft.network.chat.Component;

final class VizualsScreen extends Screen {
    VizualsScreen() {
        super(Component.literal("xxxrng vizuals"));
    }

    @Override
    protected void init() {
        Config c = VizualsClient.config;
        toggle(0, "Слід", () -> c.trail, () -> c.trail = !c.trail);
        toggle(1, "Ефект удару", () -> c.hitEffect, () -> c.hitEffect = !c.hitEffect);
        toggle(2, "Лічильник ударів", () -> c.hitCounter, () -> c.hitCounter = !c.hitCounter);
        toggle(3, "Компас", () -> c.compass, () -> c.compass = !c.compass);
        toggle(4, "Ціна за штуку", () -> c.unitPrice, () -> c.unitPrice = !c.unitPrice);
        button(5, particleLabel(), b -> {
            c.particle = (c.particle + 1) % VizualsClient.PARTICLES.size();
            b.setMessage(Component.literal(particleLabel()));
        });
        button(6, "Таймер: +5 хв", b ->
                VizualsClient.timerEnd = Math.max(VizualsClient.timerEnd, System.currentTimeMillis()) + 300_000L);
        button(7, "Скинути таймер", b -> VizualsClient.timerEnd = 0);
        button(8, "Поставити мітку", b -> VizualsClient.addMarker(this.minecraft));
        button(9, "Видалити мітки тут", b -> VizualsClient.clearMarkers(this.minecraft));
    }

    private static String particleLabel() {
        return "Частинки: " + VizualsClient.PARTICLE_NAMES.get(VizualsClient.config.particle);
    }

    private void toggle(int slot, String name, BooleanSupplier value, Runnable flip) {
        button(slot, name + ": " + state(value), b -> {
            flip.run();
            b.setMessage(Component.literal(name + ": " + state(value)));
        });
    }

    private static String state(BooleanSupplier value) {
        return value.getAsBoolean() ? "увімк." : "вимк.";
    }

    private void button(int slot, String label, Button.OnPress action) {
        int x = this.width / 2 + (slot % 2 == 0 ? -154 : 4);
        int y = this.height / 2 - 55 + slot / 2 * 24;
        this.addRenderableWidget(Button.builder(Component.literal(label), action).bounds(x, y, 150, 20).build());
    }

    @Override
    public void extractRenderState(GuiGraphicsExtractor graphics, int mouseX, int mouseY, float delta) {
        super.extractRenderState(graphics, mouseX, mouseY, delta);
        graphics.centeredText(this.font, "xxxrng vizuals", this.width / 2, this.height / 2 - 76, 0xFFB98CFF);
    }

    @Override
    public void onClose() {
        VizualsClient.config.save();
        super.onClose();
    }

    @Override
    public boolean isPauseScreen() {
        return false;
    }
}
