import { expect, test } from '@playwright/test'
test('el menú lleva a cada sección y marca dónde estás', async ({ page }) => {
  await page.goto('/')
  const menu = page.getByRole('navigation', { name: 'Principal' })
  await menu.getByRole('link', { name: 'Mecánicas' }).click()
  await expect(page).toHaveURL(/mecanicas$/)
  await expect(menu.getByRole('link', { name: 'Mecánicas' })).toHaveClass('active')
})
test('el color elegido sigue puesto al recargar', async ({ page }) => {
  await page.goto('/')
  await page.getByRole('button', { name: 'Color de la página' }).click()
  await page.getByRole('button', { name: 'Verde' }).click()
  await expect(page.locator('html')).toHaveAttribute('data-tema', 'verde')
  await page.reload()
  await expect(page.locator('html')).toHaveAttribute('data-tema', 'verde')
})
test('Acceso se abre, avisa si algo no coincide y se cierra con Esc', async ({
  page,
}) => {
  await page.goto('/')
  await page.getByRole('button', { name: 'Acceso' }).click()
  const ventana = page.getByRole('dialog', { name: 'Acceso' })
  await ventana.getByLabel('Usuario').fill('nadie')
  await ventana.getByLabel('Contraseña').fill('mal')
  await ventana.getByRole('button', { name: 'Entrar', exact: true }).click()
  await expect(ventana.getByRole('alert')).toContainText('no coinciden')
  await page.keyboard.press('Escape')
  await expect(ventana).toBeHidden()
})
test('una dirección inventada enseña una salida', async ({ page }) => {
  await page.goto('/no-existe')
  await expect(page.getByRole('heading', { level: 1 })).toHaveText(/no existe/)
  await page.getByRole('link', { name: 'Volver al inicio' }).click()
  await expect(page).toHaveURL('/')
})
