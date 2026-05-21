<?php

if (file_exists(__DIR__ . '/../vendor/autoload.php')) {
    require_once __DIR__ . '/../vendor/autoload.php';
}

use PHPMailer\PHPMailer\Exception;
use PHPMailer\PHPMailer\PHPMailer;

class EmailService
{
    public const SMTP_HOST = 'smtp.gmail.com';
    public const SMTP_PORT = 587;
    public const SMTP_USER = 'tu_correo@gmail.com';
    public const SMTP_PASS = 'tu_clave_de_aplicacion';
    public const SMTP_FROM = 'tu_correo@gmail.com';
    public const SMTP_FROM_NAME = 'Archivo Central';

    public function enviarRecordatorio(string $correo, string $nroCarpeta, int $dias): bool
    {
        if (!class_exists(PHPMailer::class)) {
            return false;
        }

        $mailer = new PHPMailer(true);

        try {
            $mailer->isSMTP();
            $mailer->Host = self::SMTP_HOST;
            $mailer->SMTPAuth = true;
            $mailer->Username = self::SMTP_USER;
            $mailer->Password = self::SMTP_PASS;
            $mailer->SMTPSecure = PHPMailer::ENCRYPTION_STARTTLS;
            $mailer->Port = self::SMTP_PORT;
            $mailer->CharSet = 'UTF-8';

            $mailer->setFrom(self::SMTP_FROM, self::SMTP_FROM_NAME);
            $mailer->addAddress($correo);
            $mailer->isHTML(true);
            $mailer->Subject = 'Recordatorio: Devolución de Carpeta Fiscal ' . $nroCarpeta;
            $mailer->Body = $this->buildBody($nroCarpeta, $dias);
            $mailer->AltBody = sprintf(
                'La carpeta fiscal %s tiene %d días transcurridos desde su préstamo. Se solicita su pronta devolución.',
                $nroCarpeta,
                $dias
            );

            return $mailer->send();
        } catch (Exception $exception) {
            return false;
        }
    }

    private function buildBody(string $nroCarpeta, int $dias): string
    {
        $urgencia = $dias >= 10 ? 'URGENTE' : 'Recordatorio';
        $colorHeader = $dias >= 10 ? '#be123c' : '#114c5f'; // Rose 700 para urgente, Nuevo color principal para normal

        return sprintf(
            '<div style="font-family: sans-serif; max-width: 600px; margin: 20px auto; padding: 20px; border: 1px solid #e2e8f0; border-radius: 8px; background-color: #ffffff;">
                <h2 style="color: %s; border-bottom: 2px solid #e2e8f0; padding-bottom: 10px; margin-top: 0;">%s de devolución</h2>
                <div style="padding: 20px 0; color: #334155; line-height: 1.6;">
                    <p style="font-size: 16px;">Se le notifica que la carpeta fiscal <strong style="color: #114c5f;">%s</strong> registra un periodo de <strong>%d días</strong> desde su préstamo inicial.</p>
                    <p style="background-color: #f1f5f9; border-left: 4px solid %s; padding: 15px; border-radius: 0 6px 6px 0;">
                        Solicitamos tenga a bien gestionar la <strong style="color: #114c5f;">devolución física</strong> al Archivo Central a la brevedad para garantizar la disponibilidad del expediente.
                    </p>
                </div>
                <div style="margin-top: 20px; padding-top: 20px; border-top: 1px solid #f1f5f9; font-size: 12px; color: #94a3b8; text-align: center;">
                    Este es un mensaje automático del Sistema de Control de Carpetas Fiscales - Archivo Central.
                </div>
            </div>',
            $colorHeader,
            $urgencia,
            htmlspecialchars($nroCarpeta, ENT_QUOTES, 'UTF-8'),
            $dias,
            $colorHeader
        );
    }
}
